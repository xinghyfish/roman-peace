// Local, deterministic print pass. No external resources are needed.
const path = require("node:path")
const fs = require("node:fs")
const {pathToFileURL} = require("node:url")
const {chromium} = require("playwright")
const [src,dst,proof] = process.argv.slice(2)
;(async()=>{
  const mac = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
  const executablePath = process.env.CHROME_PATH || (fs.existsSync(mac) ? mac : undefined)
  const browser = await chromium.launch({executablePath,headless:true,args:['--disable-background-networking']})
  try{
    const page = await browser.newPage({viewport:{width:1200,height:1250},locale:'zh-CN'})
    const errors=[]
    page.on('pageerror',e=>errors.push(String(e)))
    await page.route(/^https?:/,r=>r.abort())
    await page.goto(pathToFileURL(path.resolve(src)).href)
    await page.evaluate(async()=>{await document.fonts.ready;await Promise.all(Array.from(document.images).filter(i=>i.src).map(i=>i.decode()))})
    await page.emulateMedia({media:'print'})
    const report=await page.evaluate(()=>{
      const all=sel=>[...document.querySelectorAll(sel)]
      const issues=[]
      const ids=all('[id]').map(n=>n.id)
      if(ids.length!==new Set(ids).size)issues.push('Duplicate IDs')
      for(const a of all('a[href^="#"]'))if(!document.getElementById(a.hash.slice(1)))issues.push('Missing link '+a.hash)
      for(const s of all('.sheet')){
        const f=s.querySelector('footer')
        if(!f)continue
        const bottom=f.getBoundingClientRect().top
        const box=s.getBoundingClientRect()
        const children=[...s.querySelectorAll('.body *')].filter(el=>!el.closest('.mapbox,.mosaic-house,.pool-cut,.fish-cut')&&el.getBoundingClientRect().height>0)
        const lowest=Math.max(...children.map(x=>x.getBoundingClientRect().bottom))
        const widest=Math.max(...children.map(x=>x.getBoundingClientRect().right-box.right))
        if(lowest>bottom-4 || widest>1 || s.scrollHeight>s.clientHeight+1)issues.push([s.dataset.number,s.id,Math.round(lowest-bottom),widest,s.scrollHeight])
      }
      for(const r of all('.resident,.source,.room,.site,.face,.voice')){
        const box=r.getBoundingClientRect()
        if([...r.children].some(el=>el.getBoundingClientRect().bottom>box.bottom+1))issues.push(['overflow',r.closest('.sheet').id,r.textContent.trim().slice(0,25)])
      }
      const pins=all('.pin').map(a=>a.getBoundingClientRect())
      const overlaps=[]
      pins.forEach((a,n)=>pins.slice(0,n).forEach((b,m)=>{if(Math.hypot(a.x-b.x,a.y-b.y)<a.width-1)overlaps.push([n+1,m+1])}))
      if(overlaps.length)issues.push(['Map pins',overlaps])
      return {pages:all('.sheet').length,images:all('[data-media]').length,links:all('a').length,issues}
    })
    console.log(JSON.stringify(report))
    if(errors.length||report.issues.length)throw Error('印刷版排版检查未通过 '+JSON.stringify(errors))
    // Keep screen art at full resolution. Embed opaque print plates as JPEG,
    // and bound transparent sprites at twice their print dimensions.
    await page.evaluate(async()=>{
      const images=[...document.querySelectorAll('[data-media]')]
      const maxSize=new Map()
      for(const el of images){
        const name=el.dataset.media
        const box=el.getBoundingClientRect()
        maxSize.set(name,Math.max(maxSize.get(name)||0,Math.ceil(2.3*Math.max(box.width,box.height))))
      }
      const prepared=new Map()
      for(const el of images){
        const name=el.dataset.media
        const opaque=name.startsWith('docs/')||/^art\/room[0-9]/.test(name)
        const scale=Math.min(1,maxSize.get(name)/Math.max(el.naturalWidth,el.naturalHeight))
        if(name.endsWith('.jpg')||(!opaque&&scale>.94))continue
        if(!prepared.has(name)){
          const canvas=document.createElement('canvas')
          canvas.width=Math.round(el.naturalWidth*scale)
          canvas.height=Math.round(el.naturalHeight*scale)
          const ctx=canvas.getContext('2d',{alpha:!opaque})
          ctx.imageSmoothingQuality='high'
          ctx.drawImage(el,0,0,canvas.width,canvas.height)
          prepared.set(name,opaque ? canvas.toDataURL('image/jpeg',.93) : canvas.toDataURL('image/png'))
        }
        el.src=prepared.get(name)
      }
      await Promise.all(images.map(el=>el.decode()))
    })
    await page.pdf({path:dst,printBackground:true,preferCSSPageSize:true,tagged:true,outline:true,timeout:120000})
    await page.reload()
    await page.emulateMedia({media:'screen'})
    await page.locator('#query').fill('福斯蒂娜')
    if(!await page.locator('#matches a').count())throw Error('找不到人物')
    await page.locator('#matches a').first().click()
    if(!page.url().includes('#'))throw Error('检索跳转失败')
    await page.locator('#map .pin').first().click()
    if(!page.url().endsWith('#site-0'))throw Error('城图跳转失败')
    await page.locator('#site-0 img').first().click()
    if(!await page.locator('dialog').isVisible())throw Error('打开大图失败')
    await page.locator('#swap').click()
    await page.locator('dialog img').evaluate(el=>el.decode())
    if(!await page.locator('#caption').textContent().then(t=>t.includes('实机街景')))throw Error('街景切换失败')
    await page.keyboard.press('Escape')
    await page.locator('[data-audio]').first().click()
    await page.waitForFunction(()=>document.querySelector('button.playing')!==null,null,{timeout:3500})
    await page.locator('[data-audio]').first().click()
    for(const width of [390,768,1200]){
      await page.setViewportSize({width,height:920})
      const overflow=await page.evaluate(()=>document.documentElement.scrollWidth-innerWidth)
      if(overflow>1)throw Error('页面过宽 '+width+' by '+overflow)
      if(width===390 && proof){
        await page.locator('#cover').screenshot({path:path.resolve(proof,'mobile.png')})
        await page.locator('#site-24').screenshot({path:path.resolve(proof,'entry.png')})
      }
    }
    if(errors.length)throw Error(errors.join(','))
    console.log('书内跳转、关键词检索、大图、原声和三种屏宽检查通过')
  }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
