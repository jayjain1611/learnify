import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { PDFDocument, StandardFonts, rgb } from "https://esm.sh/pdf-lib@1.17.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS"
};

function response(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
}
function wrap(text: string, max = 88) {
  const words = text.replace(/\r/g, "").split(/\s+/);
  const lines: string[] = [];
  let line = "";
  for (const word of words) {
    if (!word) continue;
    const candidate = line ? line + " " + word : word;
    if (candidate.length > max && line) { lines.push(line); line = word; }
    else line = candidate;
  }
  if (line) lines.push(line);
  return lines;
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return response({ error: "Method not allowed" }, 405);
  try {
    const url = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !anonKey || !serviceKey) throw new Error("Supabase function environment is incomplete.");

    const authHeader = req.headers.get("Authorization");
    if (!authHeader) return response({ error: "Authentication required." }, 401);
    const authClient = createClient(url, anonKey, { global: { headers: { Authorization: authHeader } } });
    const { data: authData, error: authError } = await authClient.auth.getUser();
    if (authError || !authData.user) return response({ error: "Invalid session." }, 401);

    const admin = createClient(url, serviceKey);
    const { data: role, error: roleError } = await admin.from("user_roles").select("role").eq("user_id", authData.user.id).eq("role", "admin").maybeSingle();
    if (roleError || !role) return response({ error: "Administrator permission required." }, 403);

    const payload = await req.json();
    const lessonId = payload?.lesson_id;
    if (typeof lessonId !== "string") return response({ error: "lesson_id is required." }, 400);

    const { data: lesson, error: lessonError } = await admin.from("lessons")
      .select("id,lesson_number,title,duration_minutes,overview,teacher_notes,lesson_content,unit_id")
      .eq("id", lessonId).single();
    if (lessonError || !lesson) return response({ error: "Lesson not found." }, 404);
    const { data: unit, error: unitError } = await admin.from("units").select("id,title,curriculum_version_id").eq("id", lesson.unit_id).single();
    if (unitError || !unit) throw unitError;
    const { data: curriculum, error: curriculumError } = await admin.from("curriculum_versions").select("subject,grade_level,title").eq("id", unit.curriculum_version_id).single();
    if (curriculumError || !curriculum) throw curriculumError;

    const pdf = await PDFDocument.create();
    const font = await pdf.embedFont(StandardFonts.Helvetica);
    const bold = await pdf.embedFont(StandardFonts.HelveticaBold);
    let page = pdf.addPage([612, 792]);
    const margin = 48;
    let y = 744;
    const addLine = (text: string, opts: { bold?: boolean; size?: number; color?: ReturnType<typeof rgb>; gap?: number } = {}) => {
      const size = opts.size ?? 11;
      const lines = wrap(text, Math.floor(515 / (size * 0.52)));
      for (const part of lines) {
        if (y < 55) { page = pdf.addPage([612, 792]); y = 744; }
        page.drawText(part, { x: margin, y, size, font: opts.bold ? bold : font, color: opts.color ?? rgb(0.12, 0.25, 0.20) });
        y -= size + 6;
      }
      y -= opts.gap ?? 3;
    };
    addLine("LEARNIFY · MATHEMATICS", { bold: true, size: 10, color: rgb(0.08, 0.52, 0.34), gap: 8 });
    addLine(curriculum.title, { bold: true, size: 20, gap: 4 });
    addLine(`Grade ${curriculum.grade_level} · ${curriculum.subject} · ${unit.title}`, { size: 10, color: rgb(0.35, 0.43, 0.38), gap: 12 });
    addLine(`Lesson ${lesson.lesson_number}: ${lesson.title}`, { bold: true, size: 16, gap: 8 });
    addLine(`Duration: ${lesson.duration_minutes} minutes`, { size: 10, gap: 10 });
    if (lesson.overview) { addLine("LEARNING OVERVIEW", { bold: true, size: 12 }); addLine(lesson.overview, { size: 11, gap: 8 }); }
    const sequence = lesson.lesson_content?.teaching_sequence;
    if (Array.isArray(sequence) && sequence.length) {
      addLine("LESSON CONTENT", { bold: true, size: 12 });
      for (const item of sequence) addLine("• " + String(item), { size: 11, gap: 2 });
      y -= 5;
    }
    if (lesson.teacher_notes) { addLine("TEACHER NOTES", { bold: true, size: 12 }); addLine(lesson.teacher_notes, { size: 11 }); }
    addLine("Learnify · Understand. Apply. Master.", { bold: true, size: 9, color: rgb(0.08, 0.52, 0.34), gap: 0 });

    const bytes = await pdf.save();
    const path = `generated/${unit.id}/lesson-${lesson.lesson_number}-${crypto.randomUUID()}.pdf`;
    const { error: uploadError } = await admin.storage.from("curriculum-documents").upload(path, bytes, { contentType: "application/pdf", upsert: false });
    if (uploadError) throw uploadError;
    const { data: document, error: insertError } = await admin.from("curriculum_documents").insert({
      unit_id: unit.id,
      title: `Lesson ${lesson.lesson_number} – ${lesson.title}`,
      document_kind: "lesson_plan",
      source: "generated",
      storage_path: path,
      mime_type: "application/pdf",
      file_size_bytes: bytes.length,
      uploaded_by: authData.user.id
    }).select().single();
    if (insertError) throw insertError;
    const { data: signed, error: signedError } = await admin.storage.from("curriculum-documents").createSignedUrl(path, 60);
    if (signedError) throw signedError;
    return response({ success: true, document, signed_url: signed.signedUrl });
  } catch (error) {
    console.error("generate-curriculum-pdf", error);
    return response({ error: error instanceof Error ? error.message : "PDF generation failed." }, 400);
  }
});
