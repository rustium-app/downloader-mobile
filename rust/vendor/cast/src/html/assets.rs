//! Inline CSS, scripts and icons for the browser pages. No external resources:
//! the pages work offline on the home network. The icons, the Downloader's
//! own R tile and the wordmark are copies of the Rustium brand files
//! (rustium-brand\svg), drawn inline; copy them over again when the brand
//! kit changes.

/// Brand icons by name.
const ICONS: &[(&str, &str)] = &[
    ("play", include_str!("icons/play.svg")),
    ("pause", include_str!("icons/pause.svg")),
    ("download", include_str!("icons/download.svg")),
    ("videos", include_str!("icons/videos.svg")),
    ("music", include_str!("icons/music.svg")),
    ("images", include_str!("icons/images.svg")),
    ("file", include_str!("icons/file.svg")),
    ("warning", include_str!("icons/warning.svg")),
    ("stream", include_str!("icons/stream.svg")),
    ("link", include_str!("icons/link.svg")),
];

/// The Downloader's own mark: the R from gold to burgundy, rose foot.
const APP_ICON: &str = include_str!("icons/rustium-downloader-icon.svg");
const WORDMARK: &str = include_str!("icons/rustium-wordmark-on-dark.svg");
/// The tab icon: the same R drawn for 16 px, without the tile's rim, which
/// would smear at that size.
const FAVICON_SVG: &str = include_str!("icons/rustium-downloader-favicon-16.svg");

/// Readies a brand SVG for inline use: its size comes from CSS, it is hidden
/// from screen readers, and its gradient ids carry `prefix`, so two icons
/// with the same internal ids never borrow each other's colours.
fn inline(svg: &str, prefix: &str, class: &str) -> String {
    let end = svg.find('>').unwrap_or(svg.len());
    let (tag, rest) = svg.split_at(end);
    let tag = strip_attr(&strip_attr(tag, "width"), "height");
    let tag = tag.replacen("<svg ", &format!("<svg class=\"{class}\" aria-hidden=\"true\" focusable=\"false\" "), 1);
    format!("{tag}{rest}")
        .replace("id=\"", &format!("id=\"{prefix}-"))
        .replace("url(#", &format!("url(#{prefix}-"))
        .replace(" role=\"img\"", "")
}

/// Removes the first ` name="..."` attribute from an opening tag.
fn strip_attr(tag: &str, name: &str) -> String {
    let key = format!(" {name}=\"");
    let Some(start) = tag.find(&key) else { return tag.to_string() };
    let after = start + key.len();
    let Some(len) = tag[after..].find('"') else { return tag.to_string() };
    format!("{}{}", &tag[..start], &tag[after + len + 1..])
}

/// A brand icon by name (a file icon for names it doesn't know).
pub(crate) fn icon(name: &str) -> String {
    icon_with_class(name, "i")
}

pub(crate) fn icon_with_class(name: &str, class: &str) -> String {
    let (name, svg) = ICONS.iter().find(|(n, _)| *n == name).copied().unwrap_or(("file", include_str!("icons/file.svg")));
    inline(svg, &format!("{name}-{}", class.replace(' ', "-")), class)
}

/// The icon for a kind of file, by the kind's key.
pub(crate) fn kind_icon(kind: &str) -> String {
    icon(match kind {
        "video" => "videos",
        "audio" => "music",
        "image" => "images",
        _ => "file",
    })
}

/// The Downloader's R on its dark tile.
pub(crate) fn app_icon() -> String {
    inline(APP_ICON, "app", "app-icon")
}

/// The "Rustium" wordmark: the block letters in the text colour, the pink
/// square over the i.
pub(crate) fn wordmark() -> String {
    inline(WORDMARK, "wm", "wordmark").replacen("fill=\"#F5F5F7\"", "fill=\"currentColor\"", 1)
}

/// The tab icon, as a data URL.
pub(crate) fn favicon() -> String {
    let svg = FAVICON_SVG.trim().replace('"', "'").replace('%', "%25").replace('#', "%23").replace('<', "%3C").replace('>', "%3E");
    format!("data:image/svg+xml,{svg}")
}

pub(crate) const CSS: &str = r#"
:root{color-scheme:dark;--bg:#000;--card:#0A0A0C;--card2:#121214;--line:#26262A;--text:#F5F5F7;--muted:#8E8E96;--accent:#4ACCF5;--focus:#4ACCF5;
--ramp:linear-gradient(90deg,#75F8C2,#4ACCF5 45%,#8D60F4 80%,#FE4CA2)}
*{box-sizing:border-box}
html{font-size:clamp(16px,0.9vw + 11px,26px);-webkit-text-size-adjust:100%}
body{margin:0;background:var(--bg);color:var(--text);font-family:Inter,system-ui,-apple-system,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;line-height:1.45}
a{color:inherit;text-decoration:none}
/* A clear neon ring shows where a TV remote's arrows have moved to. */
a:focus,button:focus,input:focus,video:focus,audio:focus{outline:4px solid var(--focus);outline-offset:4px;box-shadow:0 0 0 10px rgba(74,204,245,.18)}
a:focus:not(:focus-visible),button:focus:not(:focus-visible){outline:none;box-shadow:none}
html.kbd a:focus,html.kbd button:focus{outline:4px solid var(--focus);outline-offset:4px;box-shadow:0 0 0 10px rgba(74,204,245,.18)}
.wrap{max-width:1500px;margin:0 auto;padding:1.25rem clamp(1rem,4vw,3.5rem) 3rem}
.top{display:flex;flex-wrap:wrap;align-items:center;justify-content:space-between;gap:1rem;margin-bottom:.5rem}
.brand{display:flex;align-items:center;gap:.9rem;min-width:0}
.app-icon{flex:none;width:3rem;height:3rem;display:block}
/* The block letters fill 200 of the wordmark's 280 rows; this puts their foot on the text's baseline. */
.wordmark{height:1em;width:auto;vertical-align:-.143em;margin-right:.02em}
h1{font-size:1.6rem;line-height:1.2;margin:0;font-weight:650;word-break:break-word}
.sub{color:var(--muted);margin:.35rem 0 0;font-size:.95rem}
.tabs{display:flex;flex-wrap:wrap;gap:.6rem;margin:1.25rem 0 1.25rem}
.btn{display:inline-flex;align-items:center;justify-content:center;gap:.55rem;min-height:3.25rem;padding:.65rem 1.4rem;border-radius:999px;background:var(--card2);color:var(--text);border:1px solid var(--line);font:inherit;font-size:1rem;font-weight:550;cursor:pointer;-webkit-tap-highlight-color:transparent}
.btn:hover{background:#1a1a1d;border-color:#3a3a40}
/* The main action: dark, ringed with the neon ramp. */
.btn.primary{border:2px solid transparent;background:linear-gradient(var(--card),var(--card)) padding-box,var(--ramp) border-box;font-weight:650}
.btn.primary:hover{background:linear-gradient(#17171b,#17171b) padding-box,var(--ramp) border-box}
.btn[aria-pressed=true]{background:var(--text);border-color:var(--text);color:#000}
.btn .i{width:1.35em;height:1.35em;flex:none}
#pp[data-playing="1"] .i-play,#pp:not([data-playing="1"]) .i-pause{display:none}
.arrow{font-size:1.15em;line-height:1}
.count{opacity:.65}
.grid{list-style:none;margin:0;padding:0;display:grid;gap:1rem;grid-template-columns:repeat(auto-fill,minmax(min(100%,20rem),1fr))}
.card{display:flex;align-items:center;gap:1rem;padding:.9rem;border-radius:1.1rem;background:var(--card);border:1px solid var(--line);min-height:5.75rem;height:100%}
.card:hover{background:var(--card2);border-color:#3a3a40}
.thumb{flex:none;width:4.25rem;height:4.25rem;border-radius:.9rem;display:grid;place-items:center;background:#000;border:1px solid var(--line);overflow:hidden}
.thumb img{width:100%;height:100%;object-fit:cover;display:block}
.thumb .i{width:2.2rem;height:2.2rem}
.info{min-width:0;display:flex;flex-direction:column;gap:.25rem}
.title{font-weight:600;font-size:1.05rem;line-height:1.3;overflow:hidden;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;word-break:break-word}
.meta{color:var(--muted);font-size:.9rem}
.empty{padding:3rem 1.5rem;text-align:center;color:var(--muted);background:var(--card);border:1px solid var(--line);border-radius:1.1rem}
.empty .big{font-size:1.3rem;color:var(--text);margin:0 0 .5rem;font-weight:600}
.bar{display:flex;align-items:center;gap:1rem;margin-bottom:1rem}
.bar .btn{flex:none}
.head{min-width:0;flex:1}
.head .title{font-size:1.3rem;margin:0}
.head .meta{margin:.1rem 0 0}
.stage{background:#000;border:1px solid var(--line);border-radius:1.25rem;overflow:hidden;display:flex;align-items:center;justify-content:center}
.stage video{width:100%;max-height:64vh;display:block;background:#000}
.stage img{max-width:100%;max-height:74vh;display:block}
.stage.audio{background:var(--card);flex-direction:column;gap:1.5rem;padding:2.5rem 1rem}
.stage audio{width:min(100%,42rem)}
.big-icon .i{width:6rem;height:6rem}
.controls{display:flex;flex-wrap:wrap;gap:.75rem;margin:1rem 0 0}
.status{color:var(--muted);min-height:1.5em;margin:.75rem 0 0}
.hint{color:var(--muted);font-size:.9rem;margin:.75rem 0 0}
.note{background:var(--card);border:1px solid #4a3818;color:#FFE3AD;border-radius:1.1rem;padding:1.4rem;margin:0}
.note h2{display:flex;align-items:center;gap:.6rem;margin:0 0 .6rem;font-size:1.25rem;color:#FFF1D6}
.note h2 .i{width:1.4em;height:1.4em;flex:none}
.note p{margin:.4rem 0}
.link-box{width:100%;font:inherit;font-size:.9rem;padding:.75rem .9rem;border-radius:.8rem;border:1px solid var(--line);background:#000;color:var(--text);margin:.6rem 0 0}
[hidden]{display:none!important}
/* Phones and tablets: the video's own controls work by touch, so the big
   remote-friendly playback buttons only repeat them. TVs and older browsers
   that don't know this query keep the buttons. */
@media (pointer:coarse){#ctl{display:none!important}}
@media (max-width:640px){.controls .btn{flex:1 1 calc(50% - .75rem)}h1{font-size:1.3rem}.card{min-height:5rem}.app-icon{width:2.5rem;height:2.5rem}}
"#;

/// Remote-control navigation: arrow keys move focus to the nearest control in that direction.
pub(crate) const NAV_JS: &str = r#"
(function(){
var touch='ontouchstart' in window;
function items(){return Array.prototype.filter.call(document.querySelectorAll('a[href],button,input'),function(e){return !e.disabled&&e.offsetParent!==null;});}
function move(dir){
 var cur=document.activeElement,list=items();
 if(!list.length)return false;
 if(!cur||cur===document.body||list.indexOf(cur)<0){list[0].focus();return true;}
 var a=cur.getBoundingClientRect(),ax=a.left+a.width/2,ay=a.top+a.height/2,best=null,bs=1e12;
 for(var i=0;i<list.length;i++){var el=list[i];if(el===cur)continue;
  var r=el.getBoundingClientRect(),dx=r.left+r.width/2-ax,dy=r.top+r.height/2-ay,main,cross;
  if(dir==='left'){main=-dx;cross=Math.abs(dy);}else if(dir==='right'){main=dx;cross=Math.abs(dy);}
  else if(dir==='up'){main=-dy;cross=Math.abs(dx);}else{main=dy;cross=Math.abs(dx);}
  if(main<=2)continue;var s=main+cross*2.5;if(s<bs){bs=s;best=el;}}
 if(best){best.focus();if(best.scrollIntoView)best.scrollIntoView({block:'nearest',inline:'nearest'});return true;}
 return false;}
var root=document.documentElement;
function kbd(on){var c=(' '+root.className+' ').replace(' kbd ',' ');root.className=(on?c+' kbd':c).replace(/^\s+|\s+$/g,'');}
document.addEventListener('mousedown',function(){kbd(false);});
document.addEventListener('touchstart',function(){kbd(false);});
var keys={37:'left',38:'up',39:'right',40:'down'};
document.addEventListener('keydown',function(e){
 kbd(true);
 var dir=keys[e.keyCode];if(!dir)return;
 var t=document.activeElement,tag=t&&t.tagName;
 if(tag==='VIDEO'||tag==='AUDIO')return;
 if(tag==='INPUT'&&(dir==='left'||dir==='right'))return;
 if(move(dir))e.preventDefault();});
window.rustiumFocus=function(el){if(el&&!touch){kbd(true);el.focus();}};
})();
"#;

/// Home page: type filter tabs and first-card focus for remote controls.
pub(crate) const HOME_JS: &str = r#"
(function(){
var tabs=document.querySelectorAll('[data-filter]');
for(var i=0;i<tabs.length;i++){tabs[i].addEventListener('click',function(){
 var k=this.getAttribute('data-filter');
 for(var j=0;j<tabs.length;j++)tabs[j].setAttribute('aria-pressed',tabs[j]===this?'true':'false');
 var li=document.querySelectorAll('.grid li');
 for(var n=0;n<li.length;n++)li[n].hidden=!(k==='all'||li[n].getAttribute('data-kind')===k);});}
window.rustiumFocus(document.querySelector('.card'));
})();
"#;

/// Player page: play/pause and seek buttons, media keys, unsupported-format fallback.
pub(crate) const PLAYER_JS: &str = r#"
(function(){
function $(id){return document.getElementById(id);}
// A button's words live in its .lbl, so changing them keeps its icon.
function label(b,t){if(!b)return;var l=b.querySelector('.lbl');(l||b).textContent=t;}
var m=$('m'),note=$('note'),stage=$('stage'),ctl=$('ctl'),st=$('status'),pp=$('pp'),hint=$('hint');
// A TV can't keep a downloaded file, so its browser gets no Download button.
// An unrecognised TV still shows it, which does no harm.
var dlb=$('dl');
if(dlb&&/Smart[ -]?TV|Tizen|Web0S|webOS|NetCast|BRAVIA|HbbTV|Android TV|GoogleTV|CrKey|AFT[A-Z]|Roku|VIDAA|Opera TV/i.test(navigator.userAgent))dlb.hidden=true;
function say(t){if(st)st.textContent=t;}
function playing(on){if(!pp)return;pp.setAttribute('data-playing',on?'1':'0');label(pp,on?'Pause':'Play');}
function play(){if(!m)return;var p=m.play();if(p&&p.catch)p.catch(function(err){if(err&&err.name==='NotAllowedError'){say('Press Play to start.');window.rustiumFocus(pp);}});}
function toggle(){if(!m)return;if(m.paused)play();else m.pause();}
function showNote(msg){if(!note)return;if(m&&!m.paused)m.pause();if(stage)stage.hidden=true;if(ctl)ctl.hidden=true;if(hint)hint.hidden=true;note.hidden=false;say(msg||'');window.rustiumFocus(note.querySelector('button,a[href]'));}
if(m){
 m.addEventListener('error',function(){showNote('This browser could not play the file.');});
 m.addEventListener('loadedmetadata',function(){if(m.tagName==='VIDEO'&&m.videoWidth===0)showNote('This browser can play the sound but not the picture.');});
 m.addEventListener('play',function(){playing(true);});
 m.addEventListener('pause',function(){playing(false);});
 m.addEventListener('waiting',function(){say('Loading...');});
 m.addEventListener('playing',function(){say('');});
 if(pp)pp.addEventListener('click',toggle);
 if($('rw'))$('rw').addEventListener('click',function(){m.currentTime=Math.max(0,m.currentTime-10);});
 if($('ff'))$('ff').addEventListener('click',function(){m.currentTime=Math.min(m.duration||1e9,m.currentTime+30);});
 if($('fs'))$('fs').addEventListener('click',function(){
  if(m.requestFullscreen)m.requestFullscreen();else if(m.webkitRequestFullscreen)m.webkitRequestFullscreen();else if(m.webkitEnterFullscreen)m.webkitEnterFullscreen();});
 document.addEventListener('keydown',function(e){
  if(stage&&stage.hidden)return;var k=e.keyCode,t=document.activeElement,tag=t&&t.tagName;
  if(k===179){toggle();e.preventDefault();}else if(k===415){play();}else if(k===19||k===413){m.pause();}
  else if(k===417){m.currentTime+=30;}else if(k===412){m.currentTime=Math.max(0,m.currentTime-10);}
  else if(k===32&&(!tag||tag==='BODY')){toggle();e.preventDefault();}});
 if(m.hasAttribute('autoplay')&&!(stage&&stage.hidden))play();
}
var pic=$('pic');
if(pic)pic.addEventListener('error',function(){showNote('This browser could not show the picture.');});
// Playing in order: ?show=1 moves on to the next file in the order it was
// picked, when a video or song ends or after 5 seconds on a photo. A
// slideshow (photos alone) goes from the last back to the first; anything
// else stops at the end.
var showb=$('show'),showing=/[?&]show=1/.test(location.search);
function onward(){var a=$('next')||$('first');if(a)location.href=a.getAttribute('href')+'?show=1';}
if(showb){
 label(showb,showb.getAttribute(showing?'data-stop':'data-play'));
 showb.addEventListener('click',function(){location.href=location.pathname+(showing?'':'?show=1');});
}
if(showing){if(m)m.addEventListener('ended',onward);else if(pic)setTimeout(onward,5000);}
var tryb=$('try');
if(tryb)tryb.addEventListener('click',function(){note.hidden=true;if(stage)stage.hidden=false;if(ctl)ctl.hidden=false;say('Trying to play...');if(m){m.load();play();}window.rustiumFocus(pp);});
var copy=$('copy');
if(copy)copy.addEventListener('click',function(){var i=$('link');var ok=false;
 if(navigator.clipboard&&window.isSecureContext){navigator.clipboard.writeText(i.value);ok=true;}
 else{i.focus();i.select();try{ok=document.execCommand('copy');}catch(x){}}
 say(ok?'Link copied.':'Select the link above and copy it.');});
if(note&&!note.hidden)window.rustiumFocus(note.querySelector('button,a[href]'));
else window.rustiumFocus(pp||showb||document.querySelector('.controls a[href],.controls button'));
})();
"#;

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn icons_are_inline_and_keep_their_own_colours() {
        let play = icon("play");
        assert!(play.starts_with("<svg class=\"i\" aria-hidden=\"true\""), "{play}");
        assert!(!play.contains(" width=\"20\""), "the size comes from CSS");
        // Ids are renamed with the icon's own prefix, and so are the references to them.
        assert!(play.contains("id=\"play-i-"));
        assert!(play.contains("url(#play-i-"));
        assert!(!play.contains("url(#hue"));
        assert!(icon("no-such-icon").contains("id=\"file-i-"), "unknown names get the file icon");
        assert_ne!(icon_with_class("play", "i i-play"), icon("play"));
    }

    #[test]
    fn the_wordmark_takes_the_text_colour_and_keeps_its_pink_square() {
        let w = wordmark();
        assert!(w.contains("fill=\"currentColor\""));
        assert!(w.contains("width=\"40\" height=\"40\""), "only the svg's own size is removed");
        assert!(w.contains("url(#wm-"));
    }

    #[test]
    fn the_favicon_is_a_working_data_url() {
        let f = favicon();
        assert!(f.starts_with("data:image/svg+xml,%3Csvg"));
        assert!(!f.contains('"') && !f.contains('#') && !f.contains('<'));
    }
}
