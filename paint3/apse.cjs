function highTemple(P){
 const night=['131f35','203049','344b61','507281','759aa6']
 // A ruined nave opens into a lagoon. The wheel is larger than a full storey.
 let x=68
 local(x,0)
 let w=1354,top=-568
 wall(-1848,top,2730,1898,45,'182b42','56879b')
 rect(-1848,top,2730,1840,hor(-1848,2730,'142139','20344a22','0616273f','19263733'))
 for(let i=-3;i<=1;i++){
   if(i===0)continue
   let v=i<0?-633+(i+1)*392:624
   let windowColor=abs(i)===1?honeyGlass:moonGlass
   for(let k=-1;k<2;k++){
    lancet(v+k*91,321+abs(k)*68,91,422-abs(k)*68,windowColor,0,.82)
    lancet(v+k*91,-55+abs(k)*42,91,312-abs(k)*42,moonGlass,1,.37)
   }
   rosette(v,240,91,windowColor,8,0)
   archivolt(v,257,193,31,night)
   for(let s of [-1,1])rib(v+182*s,262,44,574,night,false)
   for(let k of [746,759,798])cornice(v,k,384,14,night)
   halo(v,591,272,412,windowColor[4],.21)
   halo(v,432,254,429,windowColor[3],.21)
 }
 let rr=294,cy=348
 for(let j=-3;j<4;j++){
    let h=abs(j)
    let v=j*91,y=(h===3?472:h===2?576:h===1?639:656)
    lancet(v,y,87,849-y,moonGlass,0,.71)
    if(j!==0)lancet(j*101,-315,89,348+abs(j)*38,moonGlass,0,.27)
 }
 for(let k of [-1,1]){
  let v=k*372
  lancet(v,325,81,523,moonGlass,0,.66)
  lancet(v,22,81,272,moonGlass,0,.32)
  rib(k*425,161,49,729,night)
  rib(k*453,217,61,628,night)
  curve([k*428,143,k*411,-209,k*149,-231,0,-445],night[0],39)
  curve([k*428,143,k*411,-209,k*149,-231,0,-445],night[3],3)
  for(let j=0;j<3;j++){
   let xx=k*(829+j*24)
   rib(xx,262-j*189,j===2?83:46,598+j*189,night)
  }
 }
 archivolt(0,cy,rr+78,62,night,true,pi+.044,tau-.044)
 rosette(0,cy,rr,moonGlass,12,1.5)
 archivolt(0,cy,rr+40,39,night,true,0,tau)
 for(let j=0;j<5;j++)cornice(0,834+j*14,1751,18,night)
 for(let j=-3;j<4;j++){
  let d=j*283
  archivolt(d,1090,122,34,night)
  pathD(gothic(d,946,168,331),'132b3c',night[2],11)
  rib(d-136,1072,37,235,night,false)
 }
 for(let j=0;j<14;j++){
  let k=ir(0,2)
  let x=rand(-438,401),d=rand(34,135),y=rand(637,783)
  if(k===0)halo(x,y,d*.69,d*1.63,'90d6e8',rand(.095,.22))
 }
 // The light blush is kept inside the stone border.
 halo(-27,cy+33,483,497,'72b4d6',.23)
 halo(0,cy+20,166,189,'cafeff',.32)
 halo(-64,685,490,397,'5599be',.38)
 rect(-1844,466,2732,781,vert(466,781,'1c354b00','18496640','26475bc7','122437'))
 pop()
 // Two stacks of old belfries and a Venetian viaduct in the distant haze.
 for(let [u,hh] of [[1592,309],[1874,288],[2105,427],[2782,294],[3111,555],[3210,374],[3511,615],[3697,381],[4080,493]]){
   let yy=945
   belfry(u,yy,134,hh,'24394c','7c999c',true,true,'dfbc98')
   for(let s of [-1,1]){
    let xx=u+s*107
    belfry(xx,yy,75,hh*.72,'2d4255','7ba9b6',true,true,'e8b584')
    lancet(xx,yy-hh*.68,37,hh*.35,honeyGlass,2,.78)
   }
   halo(u,yy-58,264,99,'4e8095',.58)
 }
 quay(1040,4902,873,126,'263951','737881')
 for(let k=0;k<16;k++){
  let v=1152+k*252
  for(let j=-2;j<3;j++)lancet(v+j*29,801,27,61,honeyGlass,2,.55)
  halo(v,841,181,62,'ff9362',.23)
 }
 rect(1041,884,3918,504,vert(884,504,'273b55','355f76','182734'))
 for(let j=0;j<32;j++)halo(rand(863,4120),rand(702,949),rand(202,793),rand(16,122),'6993ac',rand(.09,.34))
}
