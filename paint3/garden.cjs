function tracery(x,y,w,h,p,fracture=0){
 local(x,y)
 let n=max(1,round(w/59)),k=w/n
 let cold=alpha(p[4],.54)
 for(let i=0;i<n;i++){
   let u=i*k
   local(u+k*.5,0,(i===n-1||i===0)?fracture:0)
   rect(-k*.5-2,-h,4,h,p[0])
   rect(0,-h*.89,2,h*.89,p[1])
   for(let f of [-1,1]){
    local(0,0,0,f,1)
    curve([0,-8,k*.28,-29,k*.65,-h*.64,k*.26,-h*.783,k*.059,-h*.831,k*.12,-h*.64,k*.24,-h*.702],p[0],3)
    curve([0,-7,k*.2,-14,k*.34,-h*.37,k*.16,-h*.403,k*.016,-h*.449,k*.073,-h*.297,k*.16,-h*.35],p[1],2.5)
    curve([0,-6,k*.29,-27,k*.65,-h*.64,k*.26,-h*.783],cold,.7)
    pop()
   }
   star(0,-h*.49,k*.136,4,pi*.25,p[0],p[2],1)
   poly([0,-h*.84,5,-h*.98,0,-h-7,-4,-h*.98],p[0])
   pop()
 }
 for(let [q,m] of [[-h,6],[-h*.91,3],[-12,3],[-6,5]]){
  rect(-3,q,w+6,m,p[0]);rect(1,q,w-2,1.21,cold)
 }
 for(let i=0;i<=n;i+=2){
   let u=i*k
   for(let j of [-1,0,1])rect(u+j*4-2,-h-7,3.5,h+8,p[j+1])
   poly([u-7,-h-11,u,-h-31,u+8,-h-10,u,-h-5],p[0],p[3],1)
   rect(u-11,-h-8,22,5,p[1])
   circle(u,-h-9,4,p[2],p[0],1)
 }
 pop()
}
function firestand(x,y,z,s,cold=0){
 local(x,y)
 let h=y-z,w=11*s
 rect(-w*.48,-h,w*.96,h,hor(-w*.48,w,'121320','a05f35','311d29','150f1d'))
 for(let b of [0,h*.19,h*.27,h*.67,h*.72,h*.82]){
   cornice(0,-b,rand(16,33)*s,8*s,bronze)
 }
 if(h>126){
   for(let f of [-1,1]){
    local(0,-h+100*s,0,f*s,s)
    pathD('M 0 56 Q 12 -4 35 -26 C 56 -46 32 -60 24 -43 Q 19 -37 32 -38 M -4 50 Q 34 -26 1 -58 M -4 -15 Q 4 2 14 -7',null,'181320',5.1)
    pathD('M 0 56 Q 12 -4 35 -26 C 56 -46 32 -60 24 -43',null,'895442',1.24)
    pop()
   }
 }
 cornice(0,-29*s,43*s,39*s,deepstone)
 let u=(.55+s*.48)*min(1,h*.014)
 fenlight(0,-h,u,cold)
 halo(0,-h,171*s,163*s,cold?'58c4ff':'ff8838',.23)
 halo(0,-h,39*s,49*s,cold?'d7ffff':'ffea97',.72)
 pop()
}
function peristyle(P){
 // Localised landing platforms with open railings preserve gaps over the canal.
 for(let x=-1290;x<=6270;x+=22){
   let xx=x*.01*P,y=floorAt(xx)
   if(y<0)continue
   let v=619+(381-y*100)/P
   rect(x,v+17,23,400,'0b1621')
   rect(x,v-1,23,21,'162232')
   rect(x,v,21,3,'526278')
 }
 for(let [x,w,fracture] of [[-11.8,5.56,.05],[-6.04,3.64,-.035],[2.71,4.67,.068],[7.9,1.8,0],[11.84,2,-.11],[15.99,3.79,.15],[20.71,1.63,.21],[24.4,1.85,-.15],[27.71,4.47,.021],[33.67,2.71,.17],[38.75,3.18,0],[42.58,3.16,-.081],[51.13,4.8,0],[56.37,5.79,0]]){
   let y=619+(381-100*floorAt(x))/P,u=x*100/P,t=w*100/P
   local(u,y,-atan2(floorAt(x+w)-floorAt(x),w))
   tracery(0,0,t,103/P,deepstone,fracture)
   if(t>240)chain(5,-107,t-4,-108,74,2.5,'0b1321','8d8e89')
   strand(t-11,-100,214,33,ivyCool,.66)
   for(let k=0;k<4;k++)thicket(rand(0,t),rand(-4,3),rand(31,80),rand(8,23),56,ivyCool,.84,ir(1,5))
   pop()
 }
 let dusk=['0c1220','151f2d','223b42','58645c','9b9265']
 for(let [u,y,s] of [[-639,978,1.21],[-246,967,.72],[681,967,1.23],[1231,955,1.3],[1820,915,.93],[2102,946,1.03],[2920,955,1.07],[3478,963,1.41],[3864,959,.89],[4673,969,.91],[5290,949,1.63]]){
   local(u,y,0,s)
   let n=ir(3,6),p=chance(.43)?ivyAmber:ivyCool
   for(let j=0;j<6;j++){
    let a=j/6
    let w=216*(1-a*.51)
    blockface(-w/2+j*6,-j*19,w,22,deepstone[1],deepstone[4])
    cornice(j*6,-j*19,w+12,8,deepstone)
   }
   for(let i=0;i<n;i++){
    let xx=rand(-63,92),h=rand(55,112)
    let q=ir(0,2)
    switch(q){
     case 0: candle(xx,-115-rand(7,41),rand(1,1.76));break
     case 1: blockface(xx,-141,rand(25,43),46,'182032','584d56');star(xx+15,-126,8,4,0,'9a7c57');break
     case 2: sedge(xx,-94,26,.68,dusk);break
    }
   }
   bunch(16,-99,122,104,p,.69)
   thicket(-67,-42,56,24,74,p,.84,5)
   pop()
 }
 for(let [x,y] of stageLamps){
  let u=x*100/P,v=619+(381-100*floorAt(x))/P,q=v-y*100/P
  let scale=rand(.67,1.04)
  let bent=x===12.81||x===39.32, bare=x===21.63||x===43.61
  if(y<1.1){
    for(let j=0;j<6;j++){
      let a=rand(-53,41)
      let b=rand(16,49)
      blockface(u+a,v-b,29,b,'221926','514347')
      candle(u+a+9,v-b-24,rand(.86,1.4))
    }
    halo(u,v-47,102,63,'ff994f',.186)
  }else{
    if(bare){
      local(u,v);g.globalAlpha=0;firestand(0,0,q-v,scale,0);pop()
      const standSeed=seed
      rib(u,v-121,48,129,deepstone,false)
      cornice(u,v-121,87,17,bronze)
      for(let k=0;k<3;k++)circle(u,v-171,47-k*7,null,['1c1821','825f45','161c25'][k],k?2.4:7)
      local(u,v-171,bent?-.6:.53);star(0,0,32,4,0,'281e20','775637',2,.27);pop();seed=standSeed
    }else{
      local(u,v,bent?-.15:0,1,bent?.693:1)
      firestand(0,0,q-v,scale,+(x>34&&x<45))
      pop()
    }
  }
  sedge(u-16,v,29,.69,ivyCool)
  if(!bare&&!bent)halo(u,q,94,121,x>34&&x<45?'4e8eaf':'ed7f41',.097)
 }
 // Clinging flowers, reliefs and heavier piers where the deck changes character.
 for(let [x,y,s] of [[-924,971,1.07],[879,965,1],[1731,917,1.22],[3051,962,1.06],[4260,964,.85],[4906,990,1.24],[5710,978,.95]]){
  let p=x<1000||x>3090?ivyCool:ivyWarm
  for(let i=0;i<8;i++){
   let a=rand(-147,147)
   thicket(x+a,y+rand(-24,7),88,32,110,p,s,4)
   sedge(x+a,y,13,s,ivyAmber)
  }
 }
 for(let x of [-1016,888,2103,3571,5082,5941]){
  let h=x===888?237:rand(143,341)
  let y=619+(381-100*max(0,floorAt(x*.01*P)))/P
  for(let a of [-1,1])rib(x+a*44,y-h+31,46,h-37,deepstone,false)
  rib(x,y-h,69,h-13,slate,false)
  cornice(x,y-h,169,33,bronze)
  for(let j=0;j<4;j++){
   let u=x+rand(-52,53)
   candle(u,y-h-rand(33,46),rand(1.3,1.79))
  }
  bunch(x,y-h+21,156,h*.92,ivyCool,.92)
  halo(x,y-h-32,146,89,'ff9d48',.127)
 }
}
