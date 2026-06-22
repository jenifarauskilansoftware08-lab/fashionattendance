with open('empAttendance.aspx', 'r', encoding='utf-8') as f:
    text = f.read()

CLOCK_CSS = """
        /* ===== Custom Clock Time Picker ===== */
        .clk-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,0.5);z-index:999999;justify-content:center;align-items:center;}
        .clk-overlay.show{display:flex;}
        .clk-picker{background:#fff;border-radius:16px;width:290px;box-shadow:0 8px 32px rgba(0,0,0,0.25);overflow:hidden;font-family:'Outfit','Inter',sans-serif;}
        .clk-header{background:#6366f1;padding:20px 24px 16px;color:#fff;}
        .clk-header-lbl{font-size:0.65rem;font-weight:700;letter-spacing:.1em;opacity:.75;text-transform:uppercase;margin-bottom:6px;}
        .clk-time-row{display:flex;align-items:center;gap:2px;}
        .clk-h,.clk-m{font-size:3.2rem;font-weight:700;cursor:pointer;border-radius:8px;padding:0 6px;line-height:1;}
        .clk-h.on,.clk-m.on{background:rgba(255,255,255,.25);}
        .clk-colon{font-size:2.8rem;font-weight:700;opacity:.8;}
        .clk-ampm{display:flex;flex-direction:column;margin-left:10px;gap:3px;}
        .clk-ampm span{font-size:.8rem;font-weight:700;cursor:pointer;padding:4px 8px;border-radius:6px;opacity:.55;}
        .clk-ampm span.on{opacity:1;background:rgba(255,255,255,.25);}
        .clk-face-wrap{padding:20px;display:flex;justify-content:center;}
        .clk-face{width:220px;height:220px;border-radius:50%;background:#f1f5f9;position:relative;}
        .clk-dot{width:8px;height:8px;background:#6366f1;border-radius:50%;position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);z-index:2;}
        .clk-hand{position:absolute;width:2px;background:#6366f1;bottom:50%;left:50%;transform-origin:bottom center;border-radius:2px 2px 0 0;z-index:1;margin-left:-1px;}
        .clk-hand-tip{position:absolute;width:32px;height:32px;background:#6366f1;border-radius:50%;top:0;left:50%;transform:translate(-50%,-50%);z-index:2;}
        .clk-num{position:absolute;width:34px;height:34px;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:.85rem;font-weight:600;color:#1e293b;cursor:pointer;transform:translate(-50%,-50%);transition:background .15s,color .15s;user-select:none;}
        .clk-num:hover{background:#e0e7ff;color:#4338ca;}
        .clk-num.on{background:#6366f1;color:#fff;}
        .clk-btns{display:flex;justify-content:flex-end;padding:8px 16px 16px;gap:8px;}
        .clk-btn{padding:8px 20px;border:none;background:none;font-size:.85rem;font-weight:700;cursor:pointer;border-radius:8px;color:#6366f1;font-family:inherit;}
        .clk-btn:hover{background:#eef2ff;}
        .clk-btn.ok{background:#6366f1;color:#fff;}
        .clk-btn.ok:hover{background:#4f46e5;}
"""

CLOCK_JS = """
        <script>
        (function(){
            var ov=null,curInput=null,view='h',sH=12,sM=0,sP='AM';
            function build(){
                ov=document.createElement('div');
                ov.className='clk-overlay';
                ov.innerHTML='<div class="clk-picker" onclick="event.stopPropagation()">'+
                '<div class="clk-header"><div class="clk-header-lbl">SELECT TIME</div>'+
                '<div class="clk-time-row">'+
                '<span class="clk-h on" id="clkH" onclick="CLP.sv(\'h\')">12</span>'+
                '<span class="clk-colon">:</span>'+
                '<span class="clk-m" id="clkM" onclick="CLP.sv(\'m\')">00</span>'+
                '<div class="clk-ampm"><span id="clkAM" onclick="CLP.sp(\'AM\')">AM</span><span id="clkPM" onclick="CLP.sp(\'PM\')">PM</span></div>'+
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
                    var r=el.value.match(/(\d+):(\d+)\s*(AM|PM)/i);
                    if(r){sH=parseInt(r[1]);sM=parseInt(r[2]);sP=r[3].toUpperCase();}
                    else{var nw=new Date();sH=nw.getHours()%12||12;sM=0;sP=nw.getHours()>=12?'PM':'AM';}
                    view='h';ov.classList.add('show');setTimeout(draw,30);
                },
                sv:function(v){view=v;draw();},
                sp:function(p){sP=p;upd();},
                ok:function(){
                    if(curInput){
                        curInput.value=(sH<10?'0':'')+sH+':'+(sM<10?'0':'')+sM+' '+sP;
                        curInput.dispatchEvent(new Event('change'));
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
        </script>
"""

# 1. Add CSS before </style>
text = text.replace('\n        </style>', CLOCK_CSS + '\n        </style>', 1)

# 2. Add JS just before </asp:Content> of head section
text = text.replace('        </asp:Content>\n\n    <asp:Content ContentPlaceHolderID="MainContent"',
                    CLOCK_JS + '\n        </asp:Content>\n\n    <asp:Content ContentPlaceHolderID="MainContent"', 1)

# 3. Remove flatpickr timepicker init, replace with initClockPickers()
OLD_TP = """                    // Initialize Time Pickers with 12-hour AM/PM format
                    flatpickr('.timepicker', {
                        enableTime: true,
                        noCalendar: true,
                        dateFormat: 'h:i K',
                        time_24hr: false,
                        allowInput: false,
                        disableMobile: false,
                        onChange: function (selectedDates, dateStr, instance) {
                            if (instance && instance.input && (
                                instance.input.id === '<%= reqPermFrom.ClientID %>' ||
                                instance.input.id === '<%= reqPermTo.ClientID %>')) {
                                calcPermHours();
                            }
                            if (typeof updateSummaryData === 'function') updateSummaryData();
                        }
                    });"""
NEW_TP = "                    // Initialize custom clock pickers\n                    initClockPickers();"
text = text.replace(OLD_TP, NEW_TP)

# 4. Remove mdtimepicker mleShowForm and replace with initClockPickers call
OLD_MLE = """                        // Init the time picker for the MLE overlay (AM/PM format)
                        if (typeof flatpickr === 'function') {
                            var el = document.getElementById('mleOutTime');
                            if (el && !el._flatpickr) {
                                flatpickr(el, {
                                    enableTime: true,
                                    noCalendar: true,
                                    dateFormat: 'h:i K',
                                    time_24hr: false,
                                    allowInput: false,
                                    disableMobile: false
                                });
                            }
                        }"""
NEW_MLE = "                        initClockPickers();"
text = text.replace(OLD_MLE, NEW_MLE)

with open('empAttendance.aspx', 'w', encoding='utf-8') as f:
    f.write(text)
print("Done - custom clock picker injected!")
