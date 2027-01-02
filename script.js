const toggle=document.querySelector('.menu-toggle');
const nav=document.querySelector('.main-nav');
if(toggle&&nav){
 toggle.addEventListener('click',()=>{const open=nav.classList.toggle('open');toggle.setAttribute('aria-expanded',String(open));toggle.setAttribute('aria-label',open?'Close navigation':'Open navigation')});
 nav.querySelectorAll('a').forEach(a=>a.addEventListener('click',()=>{nav.classList.remove('open');toggle.setAttribute('aria-expanded','false')}));
}
const year=document.getElementById('year');if(year)year.textContent=new Date().getFullYear();

const form=document.getElementById('enquiry-form');
if(form){
 form.addEventListener('submit',async event=>{
  event.preventDefault();
  const feedback=form.querySelector('.form-feedback');
  const submit=form.querySelector('[type="submit"]');
  const original=submit.textContent;
  const values=new FormData(form);
  feedback.textContent='';
  submit.disabled=true;submit.textContent='Sending…';
  try{
   const {createClient}=await import('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.121.0/+esm');
   const client=createClient('https://zfdlexobfbysavvbkntm.supabase.co','sb_publishable_W6Dij3I_bEas1RuDXyuEww_Ah3OQ31-');
   const relationship=values.get('relationship')||'Not specified';
   const grade=values.get('grade')||'Not specified';
   const subject=values.get('subject')||'General enquiry';
   const goals=values.get('goals')||'No additional goals supplied.';
   const message=['Enquiry for: '+relationship,'Grade / level: '+grade,'Learning goals: '+goals].join('\n');
   const {error}=await client.from('enquiries').insert({
    name:String(values.get('name')||'').trim(),
    email:String(values.get('email')||'').trim().toLowerCase(),
    subject:subject,
    message:message,
    source:'homepage'
   });
   if(error)throw error;
   feedback.textContent='Thank you! Your enquiry has been received. The Learnify team will follow up using the email address you provided.';
   form.reset();
  }catch(error){
   feedback.textContent='We could not send your enquiry right now. Please try again later or contact Learnify directly.';
   console.error('Learnify enquiry submission failed:',error);
  }finally{submit.disabled=false;submit.textContent=original;}
 });
}
