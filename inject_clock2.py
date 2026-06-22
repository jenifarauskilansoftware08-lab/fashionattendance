with open('empAttendance.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

js_block = """        <script>
        (function(){
            var ov=null,curInput=null,view='h',sH=12,sM=0,sP='AM';
            function build(){
                ov=document.createElement('div');
                ov.className='clk-overlay';
                ov.innerHTML='<div class="clk-picker" onclick="event.stopPropagation()">'+
                '<div class="clk-header"><div class="clk-header-lbl">SELECT TIME</div>'+
                '<div class="clk-time-row">'+
                '<span class="clk-h on" id="clkH" onclick="CLP.sv(\\'h\\')">12</span>'+
                '<span class="clk-colon">:</span>'+
                '<span class="clk-m" id="clkM" onclick="CLP.sv(\\'m\\')">00</span>'+
                '<div class="clk-ampm"><span id="clkAM" onclick="CLP.sp(\\'AM\\')">AM</span><span id="clkPM" onclick="CLP.sp(\\'PM\\')">PM</span></div>'+
                '</div></div>'+
                '<div class="clk-face-wrap"><div class="clk-face" id="clkFace">'+
                '<div class="clk-dot"></div><div class="clk-hand" id="clkHand"><div class="clk-hand-tip"></div></div>'+
                '</div></div>'+
                '<div class="clk-btns">'+
                '<button class="clk-btn" onclick="CLP.close()">CANCEL</button>'+
                '<button class="clk-btn ok" onclick="CLP.ok()">OK</button>'+
                '</div></div>';
                document.body.appendChild(ov);
                ov.addEventListener('click',function(){CLP.close();});
            }
            function upd(){
                var h=document.getElementById('clkH'),m=document.getElementById('clkM');
                var am=document.getElementById('clkAM'),pm=document.getElementById('clkPM');
                if(h){h.textContent=(sH<10?'0':'')+sH;h.className='clk-h'+(view==='h'?' on':'');}
                if(m){m.textContent=(sM<10?'0':'')+sM;m.className='clk-m'+(view==='m'?' on':'');}
                if(am){am.className=sP==='AM'?'on':'';}
                if(pm){pm.className=sP==='PM'?'on':'';}
            }
            function draw(){
                var face=document.getElementById('clkFace');
                var hand=document.getElementById('clkHand');
                if(!face)return;
                face.querySelectorAll('.clk-num').forEach(function(n){n.remove();});
                var R=110,nR=80;
                if(view==='h'){
                    for(var i=1;i<=12;i++){
                        var a=(i*30-90)*Math.PI/180;
                        var n=document.createElement('div');
                        n.className='clk-num'+(sH===i?' on':'');
                        n.textContent=i;
                        n.style.left=(R+nR*Math.cos(a))+'px';
                        n.style.top=(R+nR*Math.sin(a))+'px';
                        (function(v){n.addEventListener('click',function(e){e.stopPropagation();sH=v;CLP.sv('m');});})(i);
                        face.appendChild(n);
                    }
                    if(hand){hand.style.height=(nR-2)+'px';hand.style.transform='translateX(-50%) rotate('+(sH*30)+'deg)';}
                }else{
                    var steps=[0,5,10,15,20,25,30,35,40,45,50,55];
                    steps.forEach(function(i){
                        var a=(i*6-90)*Math.PI/180;
                        var n=document.createElement('div');
                        n.className='clk-num'+(sM===i?' on':'');
                        n.textContent=(i<10?'0':'')+i;
                        n.style.left=(R+nR*Math.cos(a))+'px';
                        n.style.top=(R+nR*Math.sin(a))+'px';
                        (function(v){n.addEventListener('click',function(e){e.stopPropagation();sM=v;upd();draw();});})(i);
                        face.appendChild(n);
                    });
                    if(hand){hand.style.height=(nR-2)+'px';hand.style.transform='translateX(-50%) rotate('+(sM*6)+'deg)';}
                }
                upd();
            }
            window.CLP={
                open:function(el){
                    if(!ov)build();
                    curInput=el;
                    var val=el.value;
                    var parts=val.match(/([0-9]+):([0-9]+)\\s*(AM|PM)/i);
                    if(parts){sH=parseInt(parts[1]);sM=parseInt(parts[2]);sP=parts[3].toUpperCase();}
                    else{var nw=new Date();sH=nw.getHours()%12||12;sM=0;sP=nw.getHours()>=12?'PM':'AM';}
                    view='h';ov.classList.add('show');setTimeout(draw,30);
                },
                sv:function(v){view=v;draw();},
                sp:function(p){sP=p;upd();},
                ok:function(){
                    if(curInput){
                        curInput.value=(sH<10?'0':'')+sH+':'+(sM<10?'0':'')+sM+' '+sP;
                        curInput.dispatchEvent(new Event('change'));
                        if(typeof calcPermHours==='function')calcPermHours();
                        if(typeof updateSummaryData==='function')updateSummaryData();
                    }
                    ov.classList.remove('show');
                },
                close:function(){ov.classList.remove('show');}
            };
            window.initClockPickers=function(){
                document.querySelectorAll('.timepicker').forEach(function(el){
                    if(el.readOnly||el.dataset.clkBound)return;
                    el.dataset.clkBound='1';
                    el.readOnly=true;
                    el.style.cursor='pointer';
                    el.addEventListener('click',function(){CLP.open(el);});
                });
            };
        })();
        </script>"""

old = '\n    </asp:Content>\n\n    <asp:Content ContentPlaceHolderID="MainContent"'
new = '\n' + js_block + '\n    </asp:Content>\n\n    <asp:Content ContentPlaceHolderID="MainContent"'
result = text.replace(old, new, 1)
if result == text:
    print('NO MATCH - checking boundary')
    idx = text.find('</asp:Content>')
    print(repr(text[idx-3:idx+80]))
else:
    with open('empAttendance.aspx', 'w', encoding='utf-8') as f:
        f.write(result)
    print('Done!')
