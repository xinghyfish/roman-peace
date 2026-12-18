'use strict';
const $ = s=>document.querySelector(s);
const assets=JSON.parse($('#media').textContent);
const pages=Array.from(document.querySelectorAll('.sheet'));
const viewer=$('#viewer');
const q=$('#query'), matches=$('#matches');
for(const image of document.querySelectorAll('[data-media]')){
  image.src=assets[image.dataset.media];
  if(image.closest('a'))continue;
  image.tabIndex=0;
  image.setAttribute('role','button');
  image.setAttribute('aria-label','放大 '+image.alt);
  image.onclick=()=>{
    const large=viewer.querySelector('img');
    large.src=image.src;
    large.alt=image.alt;
    const swap=$('#swap');
    const street=image.dataset.street;
    const label=image.dataset.media.split('/').at(-1).split('.')[0];
    let showingStreet=false;
    swap.hidden=!street;
    swap.textContent='查看街景';
    $('#caption').textContent=image.alt+'　·　'+label;
    swap.onclick=()=>{
      showingStreet=!showingStreet;
      large.src=showingStreet?assets[street]:image.src;
      swap.textContent=showingStreet?'查看立面':'查看街景';
      $('#caption').textContent=image.alt+'　·　'+(showingStreet?'实机街景':label);
    };
    viewer.showModal();
  };
  image.onkeydown=e=>{if(['Enter',' '].includes(e.key)){e.preventDefault();image.click()}};
}
viewer.onclick=e=>{if(e.target===viewer||e.target.tagName==='IMG'||e.target.id==='dismiss')viewer.close()};
let audio,playing;
function stopAudio(){
  if(audio)audio.pause();
  if(playing){playing.textContent='试听';playing.classList.remove('playing')}
  playing=null;
}
for(const button of document.querySelectorAll('[data-audio]')){
  button.onclick=async()=>{
    const same=playing===button;
    stopAudio();
    if(same)return;
    playing=button;
    audio=new Audio(assets[button.dataset.audio]);
    audio.onended=stopAudio;
    button.textContent='停止'; button.classList.add('playing');
    try{await audio.play()}catch{stopAudio();button.textContent='重试'}
  };
}
let current=0;
function count(){
  current=pages.reduce((n,p,i)=>p.getBoundingClientRect().top<window.innerHeight*.48?i:n,0);
  $('.count').textContent=(current+1)+' / '+pages.length;
  $('#prev').disabled=!current;
  $('#next').disabled=current===pages.length-1;
}
const go=delta=>{const p=pages[current+delta];if(p)p.scrollIntoView()};
$('#prev').onclick=()=>go(-1);
$('#next').onclick=()=>go(1);
let scheduled=false;
window.addEventListener('scroll',()=>{if(!scheduled)requestAnimationFrame(()=>{count();scheduled=false});scheduled=true},{passive:true});
const index=[];
for(const page of pages){
  const nodes=page.querySelectorAll('article[id],.resident,.source,.face,.voice');
  for(const node of nodes.length?nodes:[page]){
    if(!node.id)node.id='entry-'+index.length;
    const text=node.textContent.replace(/\s+/g,' ').trim();
    index.push({node,page,text});
  }
}
function closeSearch(){matches.hidden=true}
function find(){
  const term=q.value.trim().toLocaleLowerCase();
  matches.replaceChildren();
  if(!term){closeSearch();return}
  let found=0;
  const ranked=index.slice().sort((a,b)=>{
    const rank=x=>x.node.querySelector('h3,b')?.textContent.toLocaleLowerCase().includes(term)?0:(x.page.id==='map'?2:1);
    return rank(a)-rank(b)
  });
  for(const {node,page,text} of ranked){
    const pos=text.toLocaleLowerCase().indexOf(term);
    if(pos<0)continue;
    const link=document.createElement('a');
    link.href='#'+node.id;
    const heading=document.createElement('strong');
    heading.textContent=page.dataset.number+'　'+page.dataset.title;
    const snippet=document.createElement('span');
    snippet.textContent=(pos>18?'…':'')+text.slice(Math.max(0,pos-18),pos+34);
    link.append(heading,snippet);link.onclick=()=>{closeSearch();q.blur()};
    matches.appendChild(link);found++;
  }
  if(!found)matches.textContent='没有找到相关条目';
  matches.hidden=false;
}
q.oninput=find;
q.onfocus=find;
q.onkeydown=e=>{
  if(e.key==='Enter'&&!matches.hidden)matches.querySelector('a')?.click();
  if(e.key==='Escape'){closeSearch();q.blur()}
};
document.addEventListener('click',e=>{if(!e.target.closest('.finder'))closeSearch()});
document.addEventListener('keydown',e=>{
  if(viewer.open||e.altKey||e.ctrlKey||e.metaKey||e.target===q)return;
  if(e.key==='/'){e.preventDefault();q.focus()}
  if(e.key==='ArrowRight')go(1);
  if(e.key==='ArrowLeft')go(-1);
  if(e.key==='Escape'){closeSearch();stopAudio()}
});
window.addEventListener('load',()=>{
  if(location.hash)document.getElementById(decodeURIComponent(location.hash.slice(1)))?.scrollIntoView();
  count();
});
count();
