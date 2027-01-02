/* Learnify Curriculum API client. Supabase Row Level Security is the access-control boundary. */
(() => {
  const client = () => {
    if (!window.learnifySupabase) throw new Error("Supabase is not configured. Add your project URL and anon key in supabase-config.js.");
    return window.learnifySupabase;
  };
  const unwrap = ({data,error}) => { if(error) throw error; return data; };
  window.CurriculumAPI = {
    client,
    async listCurricula() {
      return unwrap(await client().from("curriculum_versions").select("*").order("grade_level").order("subject").order("created_at",{ascending:false}));
    },
    async createCurriculum(payload) {
      return unwrap(await client().from("curriculum_versions").insert({...payload,created_by:(await client().auth.getUser()).data.user.id}).select().single());
    },
    async updateCurriculum(id,payload) {
      return unwrap(await client().from("curriculum_versions").update(payload).eq("id",id).select().single());
    },
    async publishCurriculum(id) {
      const units=unwrap(await client().from("units").select("id").eq("curriculum_version_id",id));
      const unitIds=units.map(u=>u.id);
      const curriculum=unwrap(await client().from("curriculum_versions").update({status:"published",published_at:new Date().toISOString()}).eq("id",id).select().single());
      if(unitIds.length) {
        const {error:unitError}=await client().from("units").update({status:"published"}).in("id",unitIds);
        if(unitError) throw unitError;
        const {error:lessonError}=await client().from("lessons").update({status:"published"}).in("unit_id",unitIds);
        if(lessonError) throw lessonError;
      }
      return curriculum;
    },
    async listUnits(curriculumId) {
      return unwrap(await client().from("units").select("*,lessons(id,lesson_number,title,duration_minutes,difficulty,status,sort_order)").eq("curriculum_version_id",curriculumId).order("sort_order"));
    },
    async createUnit(payload) {
      return unwrap(await client().from("units").insert(payload).select().single());
    },
    async createLesson(payload,standardId) {
      const lesson=unwrap(await client().from("lessons").insert(payload).select().single());
      if (standardId) {
        const link=await client().from("lesson_standards").insert({lesson_id:lesson.id,standard_id:standardId});
        if(link.error) throw link.error;
      }
      return lesson;
    },
    async listStandards() {
      return unwrap(await client().from("standards").select("*").eq("framework","CCSS-M").order("code"));
    },
    async listDocuments(unitIds) {
      if (!unitIds.length) return [];
      return unwrap(await client().from("curriculum_documents").select("*").in("unit_id",unitIds).order("created_at",{ascending:false}));
    },
    async uploadDocument({file,unitId,kind}) {
      if (file.type !== "application/pdf") throw new Error("Only PDF uploads are supported here.");
      if (file.size > 20 * 1024 * 1024) throw new Error("PDF must be 20 MB or smaller.");
      const path = "manual/" + unitId + "/" + crypto.randomUUID() + "-" + file.name.replace(/[^a-zA-Z0-9._-]/g,"_");
      const {error:uploadError} = await client().storage.from("curriculum-documents").upload(path,file,{contentType:"application/pdf",upsert:false});
      if (uploadError) throw uploadError;
      const {data:userData} = await client().auth.getUser();
      return unwrap(await client().from("curriculum_documents").insert({
        unit_id:unitId,title:file.name,document_kind:kind,source:"manual_upload",
        storage_path:path,mime_type:file.type,file_size_bytes:file.size,uploaded_by:userData.user.id
      }).select().single());
    },
    async documentUrl(path) {
      const {data,error} = await client().storage.from("curriculum-documents").createSignedUrl(path,60);
      if(error) throw error;
      return data.signedUrl;
    },
    async generateLessonPdf(lessonId) {
      const {data,error} = await client().functions.invoke("generate-curriculum-pdf",{body:{lesson_id:lessonId}});
      if(error) throw error;
      return data;
    }
  };
})();
