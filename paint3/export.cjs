if(!args.length)args.push('grain','wash','coast','apse','galleries','garden','frieze','leaves','clock','slate')
for(const a of args){
 switch(a){
 case 'grain':spectrum();break
 case 'wash':layer(a,wash,5,2);break
 case 'coast':layer(a,remote,4,2);break
 case 'apse':layer(a,highTemple,5,2);break
 case 'galleries':layer(a,colonnade,5,2);break
 case 'garden':layer(a,peristyle,5,2);break
 case 'frieze':layer(a,abutment,6,2);break
 case 'leaves':layer(a,fringe,3,2);break
 case 'clock':layer(a,mechanism,4,2);break
 case 'slate':flagstones();break
 default:throw new Error('Unknown layer '+a)
 }
}
