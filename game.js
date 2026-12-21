const tasks=[
{title:"نظّف الحقل قبل الخدمة",scene:"إزالة بقايا المحصول والحشائش",story:"يا عم حسن، قبل ما ندخل بالمحراث لازم نجهز الحقل. إيه أول تصرف سليم؟",choices:["نجمع بقايا المحصول ونتخلص من الحشائش","نبدأ الحرث فوق البقايا والحشائش","نروي الأرض ونسيب البقايا مكانها"],correct:0,explain:"مظبوط! تنظيف الحقل قبل بدء الخدمة هو أول خطوة."},
{title:"إضافة السماد البلدي المتحلل",scene:"تجهيز الأرض وإضافة السماد العضوي",story:"بعد تنظيف الأرض، هل نضيف السماد البلدي في كل الحقول بنفس المعدل؟",choices:["نضيفه دائمًا دون النظر لحالة الأرض","يضاف أثناء الخدمة إذا أوصت به حالة الأرض","نضيف سمادًا غير متحلل"],correct:1,explain:"صحيح. يضاف السماد البلدي المتحلل أثناء الخدمة إذا أوصت به حالة الأرض."},
{title:"الحرثة الأولى",scene:"قلب التربة ودفن بقايا المحصول",story:"بدأنا خدمة الأرض. ما الهدف الأساسي من الحرثة الأولى؟",choices:["قلب التربة ودفن بقايا المحصول","تسوية الأرض النهائية فقط","زراعة التقاوي قبل الحرث"],correct:0,explain:"أحسنت. الحرثة الأولى تساعد على قلب التربة ودفن بقايا المحصول."},
{title:"التهوية والتشميس",scene:"ترك الأرض بين الحرثتين",story:"بعد الحرثة الأولى، نحتاج ندي الأرض فرصة للتهوية والتشميس. نتركها قد إيه قبل الحرثة الثانية؟",choices:["يوم واحد","من 2 إلى 3 أيام","أسبوعين"],correct:1,explain:"تمام. تُترك الأرض من 2 إلى 3 أيام بين الحرثتين."},
{title:"الحرثة الثانية",scene:"حرث متعامد مع الحرثة الأولى",story:"دلوقتي جه وقت الحرثة الثانية. نمشي بالمحراث في نفس اتجاه الحرثة الأولى ولا نغير الاتجاه؟",choices:["نفس الاتجاه تمامًا","بشكل متعامد مع الحرثة الأولى","من غير حرث"],correct:1,explain:"ممتاز. تكون الحرثة الثانية متعامدة مع الحرثة الأولى لتحسين تفتيت التربة."},
{title:"إضافة السماد الفوسفاتي",scene:"نثر السماد قبل آخر حرثة",story:"قبل آخر حرثة، فيه خطوة مهمة تخص السماد الفوسفاتي. نعمل إيه؟",choices:["ننثره ويُخلط بالتربة قبل آخر حرثة حسب التوصية","نتركه على سطح الأرض بعد الزراعة","نضيفه وقت الحصاد"],correct:0,explain:"إجابة صحيحة. يضاف السماد الفوسفاتي قبل آخر حرثة ويُخلط بالتربة حسب التوصية."},
{title:"التنعيم والتسوية الجيدة",scene:"إعداد مهد مناسب للزراعة",story:"وصلنا لآخر خطوة. إيه مواصفات الأرض اللي عايزين نوصل لها؟",choices:["أرض ناعمة ومستوية وريّها منتظم دون تجمع مياه","أرض فيها منخفضات تجمع المياه","أرض بها كتل كبيرة من التربة"],correct:0,explain:"برافو! الهدف مهد زراعة ناعم ومستوي وري منتظم دون تجمع للمياه. ويُفضل التسوية بالليزر عند توافرها."}
];
let current=0,score=0,locked=false;
const $=id=>document.getElementById(id);
function render(){
 const t=tasks[current];locked=false;
 $("step").textContent=(current+1)+" من "+tasks.length;
 $("score").textContent=score;
 $("progress").style.width=(current/tasks.length*100)+"%";
 $("taskTitle").textContent=t.title;
 $("sceneLabel").textContent=t.scene;
 $("story").textContent=t.story;
 $("options").innerHTML="";
 t.choices.forEach((choice,i)=>{const b=document.createElement("button");b.className="option";b.textContent=["أ) ","ب) ","ج) "][i]+choice;b.onclick=()=>answer(i);$("options").appendChild(b)});
 $("feedback").className="feedback";$("feedback").textContent="";$("next").style.display="none";
}
function answer(n){
 if(locked)return;locked=true;const t=tasks[current];
 [...$("options").children].forEach((b,i)=>{b.disabled=true;if(i===t.correct)b.style.borderColor="#4b9b5d";if(i===n&&n!==t.correct)b.style.borderColor="#d79a3e"});
 if(n===t.correct){score+=10;$("feedback").className="feedback good";$("feedback").textContent="⭐ إجابة صحيحة! "+t.explain+" كسبت 10 نقاط."}
 else{$("feedback").className="feedback try";$("feedback").textContent="ولا يهمك، بنتعلم خطوة خطوة. "+t.explain}
 $("score").textContent=score;$("next").style.display="inline-block";$("next").textContent=current===tasks.length-1?"إنهاء المهمة":"الخطوة التالية ←";
}
function nextTask(){
 if(!locked)return;
 if(current<tasks.length-1){current++;render();return}
 $("gamePanel").style.display="none";$("finish").style.display="block";$("progress").style.width="100%";$("finalScore").textContent=score;
}
$("next").addEventListener("click",nextTask);render();
