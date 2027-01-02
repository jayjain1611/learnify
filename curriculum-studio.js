(() => {
  const $ = id => document.getElementById(id);
  const state = {user:null,curricula:[],selected:null,units:[],standards:[]};
  const showToast = message => { const el=$("toast"); el.textContent=message; el.classList.add("show"); setTimeout(()=>el.classList.remove("show"),2600); };
  const feedback = (id,message,isError=false) => { const el=$(id); if(el){el.textContent=message;el.style.color=isError?"#b54747":"#168052";} };
  const safe = value => String(value ?? "").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const statusLabel = status => status ? status[0].toUpperCase()+status.slice(1) : "Draft";

  async function boot() {
    try {
      const cfg=window.LEARNIFY_SUPABASE_CONFIG;
      if(!cfg || !cfg.url || cfg.url.includes("YOUR_PROJECT") || !cfg.anonKey || cfg.anonKey.includes("YOUR_SUPABASE")) throw new Error("Add your Supabase project URL and public anon key in supabase-config.js.");
      window.learnifySupabase=window.supabase.createClient(cfg.url,cfg.anonKey);
      $("connectionStatus").textContent="Supabase configured";
      const {data:{session}}=await window.learnifySupabase.auth.getSession();
      if(session) await enterStudio(session.user);
    } catch(e) { $("connectionStatus").textContent="Setup required"; feedback("loginFeedback",e.message,true); }
  }

  async function enterStudio(user) {
    const {data:roles,error}=await window.learnifySupabase.from("user_roles").select("role").eq("user_id",user.id);
    if(error) throw error;
    if(!roles.some(r=>r.role==="admin")) throw new Error("This account does not have the Learnify admin role. Ask an existing administrator to grant access.");
    state.user=user;
    $("authPanel").classList.add("cs-hidden");
    $("studioPanel").classList.remove("cs-hidden");
    $("adminIdentity").textContent=user.email;
    await refreshCurricula();
  }

  async function refreshCurricula() {
    state.curricula=await CurriculumAPI.listCurricula();
    $("statCurricula").textContent=state.curricula.length;
    $("curriculumList").innerHTML=state.curricula.length?state.curricula.map(c=>`<button type="button" class="cs-curriculum-item ${state.selected?.id===c.id?"active":""}" data-curriculum="${c.id}">${safe(c.title)}<small>Grade ${c.grade_level} · ${safe(c.subject)} · ${safe(c.pathway)}</small></button>`).join(""):'<p class="cs-muted">No curricula yet. Create your first programme.</p>';
    document.querySelectorAll("[data-curriculum]").forEach(b=>b.addEventListener("click",()=>selectCurriculum(b.dataset.curriculum)));
    if(state.selected) {
      const current=state.curricula.find(c=>c.id===state.selected.id);
      if(current) await selectCurriculum(current.id); else clearSelection();
    }
  }

  function clearSelection(){state.selected=null;state.units=[];$("emptyState").classList.remove("cs-hidden");$("curriculumEditor").classList.add("cs-hidden");}
  async function selectCurriculum(id) {
    state.selected=state.curricula.find(c=>c.id===id);
    if(!state.selected)return;
    state.units=await CurriculumAPI.listUnits(id);
    $("emptyState").classList.add("cs-hidden");$("curriculumEditor").classList.remove("cs-hidden");
    $("selectedMeta").textContent=`GRADE ${state.selected.grade_level} · ${state.selected.subject.toUpperCase()} · ${state.selected.pathway.toUpperCase()}`;
    $("selectedTitle").textContent=state.selected.title;
    $("selectedDescription").textContent=state.selected.description||"";
    $("selectedStatus").textContent=statusLabel(state.selected.status);
    $("publishBtn").textContent=state.selected.status==="published"?"Published":"Publish";
    $("publishBtn").disabled=state.selected.status==="published";
    $("statUnits").textContent=state.units.length;
    $("statLessons").textContent=state.units.reduce((n,u)=>n+(u.lessons?.length||0),0);
    renderUnits();renderUnitOptions();await loadDocuments();await loadStandards();
    await refreshCurriculaListHighlight();
  }
  async function refreshCurriculaListHighlight(){document.querySelectorAll("[data-curriculum]").forEach(b=>b.classList.toggle("active",b.dataset.curriculum===state.selected?.id));}
  function renderUnits() {
    $("unitList").innerHTML=state.units.length?state.units.map(u=>`<article class="cs-unit-card"><div class="cs-unit-head"><div><strong>Unit ${u.unit_number}: ${safe(u.title)}</strong><small>${u.duration_weeks??"—"} weeks · ${u.lessons?.length||0} lessons · ${safe(u.status)}</small></div><div class="cs-unit-actions"><button class="cs-mini-button" data-add-lesson="${u.id}" type="button">＋ Lesson</button></div></div><div class="cs-lesson-list">${u.lessons?.length?u.lessons.sort((a,b)=>a.sort_order-b.sort_order).map(l=>`<div class="cs-lesson-row"><div><b>${l.lesson_number}. ${safe(l.title)}</b><span> · ${l.duration_minutes} min · ${safe(l.difficulty)}</span></div><button class="cs-mini-button" data-generate-pdf="${l.id}" type="button">Generate PDF</button></div>`).join(""):'<p class="cs-muted">No lessons yet.</p>'}</div></article>`).join(""):'<div class="cs-empty"><span>🧩</span><h2>No units yet</h2><p>Add the first unit to begin building this curriculum.</p></div>';
    document.querySelectorAll("[data-add-lesson]").forEach(b=>b.addEventListener("click",()=>openLessonDialog(b.dataset.addLesson)));
    document.querySelectorAll("[data-generate-pdf]").forEach(b=>b.addEventListener("click",()=>generatePdf(b.dataset.generatePdf,b)));
  }
  function renderUnitOptions(){
    $("documentUnit").innerHTML='<option value="">Select unit</option>'+state.units.map(u=>`<option value="${u.id}">Unit ${u.unit_number}: ${safe(u.title)}</option>`).join("");
  }
  async function loadDocuments(){
    const docs=await CurriculumAPI.listDocuments(state.units.map(u=>u.id));
    $("statDocuments").textContent=docs.length;
    $("documentList").innerHTML=docs.length?docs.map(d=>`<div class="cs-document-row"><div><b>${safe(d.title)}</b><small>${safe(d.document_kind)} · ${safe(d.source)} · ${new Date(d.created_at).toLocaleDateString()}</small></div><button class="cs-mini-button" data-open-doc="${safe(d.storage_path)}" type="button">Open PDF</button></div>`).join(""):'<p class="cs-muted">No documents uploaded or generated yet.</p>';
    document.querySelectorAll("[data-open-doc]").forEach(b=>b.addEventListener("click",async()=>{try{window.open(await CurriculumAPI.documentUrl(b.dataset.openDoc),"_blank","noopener");}catch(e){showToast(e.message);}}));
  }
  async function loadStandards(){
    state.standards=await CurriculumAPI.listStandards();
    $("standardsList").innerHTML=state.standards.map(s=>`<div class="cs-standard-row"><div><b>${safe(s.code)} · ${safe(s.domain)}</b><small>${safe(s.description)}</small></div><a class="cs-mini-button" href="${safe(s.source_url)}" target="_blank" rel="noopener">Standard ↗</a></div>`).join("");
    $("lessonStandard").innerHTML='<option value="">Select standard (optional)</option>'+state.standards.map(s=>`<option value="${s.id}">${safe(s.code)}</option>`).join("");
  }
  $("loginForm").addEventListener("submit",async e=>{e.preventDefault();feedback("loginFeedback","Signing in…");try{const {data,error}=await window.learnifySupabase.auth.signInWithPassword({email:$("loginEmail").value.trim(),password:$("loginPassword").value});if(error)throw error;await enterStudio(data.user);feedback("loginFeedback","");}catch(err){feedback("loginFeedback",err.message,true);}});
  $("signOutBtn").addEventListener("click",async()=>{await window.learnifySupabase.auth.signOut();state.user=null;state.selected=null;$("studioPanel").classList.add("cs-hidden");$("authPanel").classList.remove("cs-hidden");});
  $("refreshBtn").addEventListener("click",()=>refreshCurricula().catch(e=>showToast(e.message)));
  $("newCurriculumBtn").addEventListener("click",()=>$("curriculumDialog").showModal());
  $("curriculumForm").addEventListener("submit",async e=>{if(e.submitter?.value==="cancel")return;e.preventDefault();try{const c=await CurriculumAPI.createCurriculum({subject:$("curriculumSubject").value.trim(),grade_level:Number($("curriculumGrade").value),title:$("curriculumTitle").value.trim(),description:$("curriculumDescription").value.trim(),pathway:$("curriculumPathway").value,academic_year:$("curriculumYear").value.trim()||null,status:"draft"});$("curriculumDialog").close();showToast("Curriculum created.");await refreshCurricula();await selectCurriculum(c.id);}catch(err){showToast(err.message);}});
  $("addUnitBtn").addEventListener("click",()=>{if(!state.selected)return;$("unitNumber").value=state.units.length+1;$("unitDialog").showModal();});
  $("unitForm").addEventListener("submit",async e=>{if(e.submitter?.value==="cancel")return;e.preventDefault();try{await CurriculumAPI.createUnit({curriculum_version_id:state.selected.id,unit_number:Number($("unitNumber").value),title:$("unitTitle").value.trim(),description:$("unitDescription").value.trim(),duration_weeks:Number($("unitDuration").value),sort_order:Number($("unitNumber").value)});$("unitDialog").close();showToast("Unit saved.");await selectCurriculum(state.selected.id);}catch(err){showToast(err.message);}});
  let activeUnitId=null;
  function openLessonDialog(unitId){activeUnitId=unitId;const unit=state.units.find(u=>u.id===unitId);$("lessonNumber").value=(unit?.lessons?.length||0)+1;$("lessonDialog").showModal();}
  $("lessonForm").addEventListener("submit",async e=>{if(e.submitter?.value==="cancel")return;e.preventDefault();try{const standardId=$("lessonStandard").value;const contentText=$("lessonContent").value.trim();const lesson=await CurriculumAPI.createLesson({unit_id:activeUnitId,lesson_number:Number($("lessonNumber").value),title:$("lessonTitle").value.trim(),duration_minutes:Number($("lessonDuration").value),difficulty:$("lessonDifficulty").value,overview:$("lessonOverview").value.trim(),teacher_notes:$("lessonTeacherNotes").value.trim(),lesson_content:{teaching_sequence:contentText.split("\n").filter(Boolean)},learning_objectives:standardId?[{standard_id:standardId}]:[],sort_order:Number($("lessonNumber").value)});$("lessonDialog").close();showToast("Lesson saved.");await selectCurriculum(state.selected.id);}catch(err){showToast(err.message);}});
  $("publishBtn").addEventListener("click",async()=>{if(!state.selected)return;try{await CurriculumAPI.updateCurriculum(state.selected.id,{status:"published",published_at:new Date().toISOString()});showToast("Curriculum published.");await refreshCurricula();}catch(e){showToast(e.message);}});
  $("uploadDocumentForm").addEventListener("submit",async e=>{e.preventDefault();try{const file=$("documentFile").files[0];if(!file)throw new Error("Choose a PDF first.");feedback("uploadFeedback","Uploading…");await CurriculumAPI.uploadDocument({file,unitId:$("documentUnit").value,kind:$("documentKind").value});$("documentFile").value="";feedback("uploadFeedback","Upload complete.");showToast("PDF uploaded.");await loadDocuments();}catch(err){feedback("uploadFeedback",err.message,true);}});
  async function generatePdf(id,button){const old=button.textContent;button.disabled=true;button.textContent="Generating…";try{await CurriculumAPI.generateLessonPdf(id);showToast("Lesson PDF generated. See Documents.");await loadDocuments();}catch(e){showToast("PDF generation: "+e.message);}finally{button.disabled=false;button.textContent=old;}}
  document.querySelectorAll(".cs-tab").forEach(tab=>tab.addEventListener("click",()=>{document.querySelectorAll(".cs-tab").forEach(t=>t.classList.toggle("active",t===tab));document.querySelectorAll(".cs-tab-panel").forEach(p=>p.classList.toggle("cs-hidden",p.id!==tab.dataset.tab));}));
  boot();
})();
