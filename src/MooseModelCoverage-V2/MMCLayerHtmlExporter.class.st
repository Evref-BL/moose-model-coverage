"
Exports the Layers tab of a file coverage as one self-contained HTML document (no external resource): the summary table and the legend, then ONE scrolling area with the line numbers, the source text line by line (no wrap) with its background tints (MMCLayerTintPlan), and at its right the vertical flame diagram (one column per nesting level, one rectangle per region from its first to its last line, computed by MMCFlameLayout and serialized: the script does not recompute anything). The colors are the ones of the palette and of the presenter (see summaryRows:, heatColorBlock:, tintColorBlock:, underlineColorBlock:, dimmedAlpha:). Data: dataStructure / jsonString (NeoJSON asciiOnly); document: htmlString; file: exportTo:, defaultFileReference.
"
Class {
	#name : 'MMCLayerHtmlExporter',
	#superclass : 'Object',
	#instVars : [
		'fileCoverage',
		'palette',
		'fileName',
		'modelName',
		'metricsText',
		'profile',
		'summaryRows',
		'heatColorBlock',
		'tintColorBlock',
		'underlineColorBlock',
		'dimmedAlpha',
		'flameLayout',
		'entityTable',
		'tintPlan'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'html' }
MMCLayerHtmlExporter class >> cssSource [
	"Answer the style sheet. The colors of the page come from the palette (theme and colors set by the script as CSS variables), the metrics of the text and of the columns from the Layers tab."

	^ ':root { --bg: #ffffff; --fg: #1d2330; --accent: #000000; --muted: #5d6677; --line: #c9cfdb; --panel: #f3f5f9; --lh: 21px; --fs: 14px; --lfs: 14px; --colw: 40px; --cols: 1; --vh: 600px; --mono: "Source Code Pro", ui-monospace, Menlo, Consolas, "DejaVu Sans Mono", monospace; }
:root[data-theme="dark"] { --muted: #98a2b5; --line: #3a4252; --panel: #232a3a; color-scheme: dark; }
* { box-sizing: border-box; }
html, body { height: 100%; }
body { margin: 0; display: flex; flex-direction: column; background: var(--bg); color: var(--fg); font: 14px/1.4 system-ui, -apple-system, "Segoe UI", sans-serif; }
header { flex: none; padding: 8px 12px 4px; }
h1 { font-size: 18px; margin: 0; word-break: break-all; }
#model { color: var(--muted); margin-bottom: 6px; }
table.summary { border-collapse: collapse; margin: 4px 0 8px; font-size: 13px; }
.summary th, .summary td { border: 1px solid var(--line); padding: 2px 10px; text-align: left; white-space: nowrap; }
.summary th { background: var(--panel); font-weight: 600; }
.summary td:first-child { font-weight: 600; }
.legend { display: flex; flex-wrap: wrap; gap: 4px 14px; margin: 4px 0; }
.legend .item { display: inline-flex; align-items: center; gap: 5px; font-size: 12px; }
.legend .swatch { width: 12px; height: 12px; border: 1px solid var(--line); display: inline-block; }
.legend .title { color: var(--muted); font-size: 12px; }
#controls { display: flex; flex-wrap: wrap; align-items: center; gap: 10px; margin: 4px 0; font-size: 12px; }
#controls input[type=range] { vertical-align: middle; width: 120px; }
button { background: var(--panel); color: var(--fg); border: 1px solid var(--line); border-radius: 4px; padding: 2px 10px; cursor: pointer; font: inherit; }
button:focus-visible { outline: 2px solid #3b82f6; }
#status { color: var(--muted); }
.hint { color: var(--muted); font-size: 12px; margin: 2px 0 4px; }
#empty { padding: 4px 12px; color: var(--muted); }
#viewer { flex: 1 1 auto; min-height: 200px; overflow: auto; border-top: 1px solid var(--line); position: relative; }
#content { display: flex; width: max-content; min-width: 100%; }
#gutter { position: sticky; left: 0; z-index: 3; flex: none; margin: 0; padding: 0 8px; text-align: right; color: var(--muted); background: var(--bg); border-right: 1px solid var(--line); font: var(--fs)/var(--lh) var(--mono); user-select: none; }
#code { position: relative; flex: 1 0 auto; padding: 0 12px; }
#lines { position: relative; z-index: 1; font: var(--fs)/var(--lh) var(--mono); white-space: pre; tab-size: 4; }
.l { height: var(--lh); }
#marks { position: absolute; inset: 0; pointer-events: none; z-index: 0; }
.m { position: absolute; left: 0; right: 0; border: 1px solid var(--accent); }
.m::before { content: ""; position: absolute; inset: 0; background: var(--accent); opacity: 0.1; }
#flame { position: sticky; right: 0; z-index: 3; flex: none; width: calc(var(--colw) * var(--cols)); background: var(--bg); border-left: 1px solid var(--line); user-select: none; cursor: pointer; }
.f { position: absolute; width: var(--colw); box-shadow: inset 0 0 0 1px rgba(0, 0, 0, 0.35); }
.f.leaf { box-shadow: inset 0 0 0 1px rgba(0, 0, 0, 0.35), inset 0 0 0 2px rgba(255, 255, 255, 0.7); }
.f.acc, .f.leaf.acc { box-shadow: inset 0 0 0 2px var(--accent); }
.g { position: absolute; width: var(--colw); border: 1px dashed rgba(150, 150, 150, 0.75); border-radius: 3px; pointer-events: none; }
.n { display: none; position: sticky; top: 2px; width: var(--colw); max-height: min(calc(100% - 4px), calc(var(--vh) - 4px)); writing-mode: vertical-rl; transform: rotate(180deg); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; font-size: var(--lfs); line-height: var(--colw); text-align: start; pointer-events: none; }
#flame.names .f .n { display: block; }
#tooltip { position: fixed; z-index: 10; pointer-events: none; max-width: 520px; background: var(--panel); color: var(--fg); border: 1px solid var(--line); border-radius: 6px; padding: 6px 9px; font-size: 12px; white-space: pre-wrap; word-break: break-all; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3); }
[hidden] { display: none !important; }'
]

{ #category : 'instance creation' }
MMCLayerHtmlExporter class >> for: aFileCoverage palette: aPalette fileName: aFileName modelName: aModelName metricsText: aMetricsText [
	"Answer an exporter of the layered view of aFileCoverage. aPalette gives the colors by type, the names and the text are shown in the header (nil allowed)."

	^ self new
		  setFileCoverage: aFileCoverage
		  palette: aPalette
		  fileName: aFileName
		  modelName: aModelName
		  metricsText: aMetricsText
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> htmlTemplate [
	"Answer the HTML document with the placeholders {{TITLE}}, {{CSS}}, {{JSON}} and {{JS}}: the summary table and the legend above, then one scrolling area holding the line numbers, the source text (line by line, no wrap) and the vertical flame diagram at its right."

	^ '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{TITLE}}</title>
<style>{{CSS}}</style>
</head>
<body>
<header>
<h1 id="file"></h1>
<div id="model"></div>
<table id="summary" class="summary"></table>
<div id="legend" class="legend"></div>
<div id="controls"><label>Column width <input id="colw" type="range" step="1"> <span id="colwValue"></span></label><button id="clear" type="button" title="Remove the highlight">Clear highlight</button><span id="status" aria-live="polite"></span></div>
<p class="hint">Click a frame: highlight its lines (click again or elsewhere in the diagram to clear). Cursor in the text: the frames covering its line are put forward. White inner border: leaf. Hover a frame for its details.</p>
</header>
<div id="empty" hidden>no covered region</div>
<div id="viewer"><div id="content"><pre id="gutter" aria-hidden="true"></pre><div id="code"><div id="marks"></div><div id="lines"></div></div><div id="flame" role="img" aria-label="Flame diagram: one column per nesting level, one rectangle per entity from its first to its last line"></div></div></div>
<div id="tooltip" role="tooltip" hidden></div>
<script type="application/json" id="data">{{JSON}}</script>
<script>{{JS}}</script>
</body>
</html>'
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> javascriptEvents [
	"Answer the JavaScript interactions: tooltip, click on a frame, cursor in the text, column width, and the start (inside the function of javascriptSource)."

	^ 'function frameOf(target) {
	var node = target.closest ? target.closest(".f") : null;
	return node ? frames[Number(node.getAttribute("data-i"))] : null;
}
function lineOfNode(node) {
	while (node && node !== linesEl) {
		if (node.nodeType === 1 && node.getAttribute("data-n")) { return Number(node.getAttribute("data-n")); }
		node = node.parentNode;
	}
	return 0;
}
function showTip(e) {
	var f = frameOf(e.target);
	if (!f) { tip.hidden = true; return; }
	tip.textContent = describe(f);
	tip.hidden = false;
	var x = e.clientX + 14, y = e.clientY + 14;
	if (x + tip.offsetWidth > window.innerWidth - 8) { x = e.clientX - tip.offsetWidth - 14; }
	if (y + tip.offsetHeight > window.innerHeight - 8) { y = window.innerHeight - tip.offsetHeight - 8; }
	tip.style.left = Math.max(4, x) + "px";
	tip.style.top = Math.max(4, y) + "px";
}
function cursorMoved() {
	var sel = window.getSelection();
	if (!sel || sel.rangeCount === 0) { return; }
	var range = sel.getRangeAt(0), node = range.startContainer;
	if (!linesEl.contains(node) || linesEl.children.length === 0) { return; }
	if (node === linesEl) { node = linesEl.children[Math.min(range.startOffset, linesEl.children.length - 1)]; }
	var line = lineOfNode(node);
	if (line === 0 || line === cursorLine) { return; }
	cursorLine = line;
	covering = frames.map(function (f) { return line >= f.firstLine && line <= f.lastLine; });
	deepest = covering.lastIndexOf(true);
	update();
}
function fitViewer() { root.style.setProperty("--vh", viewer.clientHeight + "px"); }
flameEl.addEventListener("mousemove", showTip);
flameEl.addEventListener("mouseleave", function () { tip.hidden = true; });
flameEl.addEventListener("click", function (e) {
	var f = frameOf(e.target);
	emphasized = (f && f.entity !== null && f.entity !== emphasized) ? f.entity : null;
	update();
});
document.getElementById("clear").addEventListener("click", function () { emphasized = null; update(); });
document.addEventListener("selectionchange", cursorMoved);
window.addEventListener("resize", fitViewer);
function start() {
	renderHeader();
	applyTheme();
	renderCode();
	renderFlame();
	var slider = document.getElementById("colw");
	slider.min = String(Math.min(8, colw));
	slider.max = String(Math.max(80, colw));
	slider.value = String(colw);
	slider.addEventListener("input", function () { setColumnWidth(Number(slider.value)); });
	setColumnWidth(colw);
	fitViewer();
	update();
}
'
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> javascriptHeader [
	"Answer the JavaScript building the header: file, model, summary table and legend (inside the function of javascriptSource)."

	^ 'function legendItem(legend, color, label) {
	var item = element("span", "item"), swatch = element("span", "swatch");
	swatch.style.background = color;
	item.appendChild(swatch);
	item.appendChild(document.createTextNode(label));
	legend.appendChild(item);
}
function renderHeader() {
	document.getElementById("file").textContent = data.file || "";
	document.getElementById("model").textContent = data.model ? "Model: " + data.model : "";
	var table = document.getElementById("summary"), head = element("tr");
	data.summary.columns.forEach(function (c) { head.appendChild(element("th", "", c)); });
	table.appendChild(head);
	data.summary.rows.forEach(function (row) {
		var tr = element("tr");
		row.forEach(function (cell) { tr.appendChild(element("td", "", cell)); });
		table.appendChild(tr);
	});
	var legend = document.getElementById("legend");
	if (data.types.length > 0) { legend.appendChild(element("span", "title", "Types (frames)")); }
	data.types.forEach(function (t) { legendItem(legend, t.color, t.name); });
	legend.appendChild(element("span", "title", "Depth (text)"));
	data.tintStyles.forEach(function (st) {
		if (st.depth === 0) { legendItem(legend, st.color, "uncovered"); }
	});
	data.depths.forEach(function (d) { legendItem(legend, d.color, String(d.depth)); });
	legend.appendChild(element("span", "title", "Underline: fine coverage"));
	document.getElementById("empty").hidden = frames.length > 0;
}
'
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> javascriptHelpers [
	"Answer the JavaScript state and helper functions (inside the function of javascriptSource)."

	^ 'var data = JSON.parse(document.getElementById("data").textContent);
var L = data.layout, T = data.theme, frames = data.frames, entities = data.entities;
var lines = data.lines, starts = data.lineStarts, tints = data.tints;
var root = document.documentElement;
var viewer = document.getElementById("viewer"), flameEl = document.getElementById("flame");
var linesEl = document.getElementById("lines"), marksEl = document.getElementById("marks");
var tip = document.getElementById("tooltip"), statusEl = document.getElementById("status");
var colw = L.columnWidth, emphasized = null, cursorLine = 0, covering = null, deepest = -1, frameEls = [];

function esc(s) { return String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;"); }
function element(tag, className, text) {
	var e = document.createElement(tag);
	if (className) { e.className = className; }
	if (text !== undefined) { e.textContent = text; }
	return e;
}
function textColorFor(hex) {
	var n = parseInt(hex.slice(1), 16);
	var lum = 0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255);
	return lum > 150 ? "#111111" : "#ffffff";
}
function entityOf(f) { return f.entity === null ? null : entities[f.entity]; }
function describe(f) {
	var e = entityOf(f);
	return (e ? e.name : "?") + " (" + (e ? e.type : "?") + ")\nLines " + f.firstLine + "-" + f.lastLine
		+ "\nInterval " + f.first + "-" + f.last + ", " + f.characters + " characters"
		+ "\nDepth " + f.depth + ", leaf: " + (f.leaf ? "yes" : "no");
}
function sliceChars(chars, a, b) { return typeof chars === "string" ? chars.slice(a, b) : chars.slice(a, b).join(""); }
'
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> javascriptSource [
	"Answer the whole JavaScript program, in one function in strict mode."

	^ '(function () {"use strict";' , self javascriptHelpers
	  , self javascriptView , self javascriptHeader
	  , self javascriptEvents , 'start();})();'
]

{ #category : 'html' }
MMCLayerHtmlExporter class >> javascriptView [
	"Answer the JavaScript functions drawing the page: theme, text with its tints, flame diagram, highlight (inside the function of javascriptSource)."

	^ 'function applyTheme() {
	root.setAttribute("data-theme", T.name);
	var s = root.style;
	s.setProperty("--bg", T.background);
	s.setProperty("--fg", T.foreground);
	s.setProperty("--accent", T.accent);
	s.setProperty("--lh", L.lineHeight + "px");
	s.setProperty("--fs", L.fontSize + "px");
	s.setProperty("--lfs", Math.round(L.labelFontHeight * 0.82) + "px");
	s.setProperty("--cols", String(L.columnCount));
	var css = "";
	data.tintStyles.forEach(function (st, k) {
		css += ".s" + k + "{background:" + st.color
			+ (st.underline ? ";text-decoration:underline;text-decoration-color:" + st.underline + ";text-decoration-thickness:2px;text-underline-offset:3px" : "") + "}";
	});
	document.head.appendChild(element("style", "", css));
}
function renderCode() {
	var parts = [], numbers = [], ti = 0;
	for (var i = 0; i < lines.length; i++) {
		var text = lines[i], start = starts[i];
		var chars = /[\ud800-\udfff]/.test(text) ? Array.from(text) : text;
		var n = chars.length, end = start + n - 1, html = "", pos = start;
		if (n > 0) {
			while (ti < tints.length && tints[ti][1] < start) { ti++; }
			for (var j = ti; j < tints.length && tints[j][0] <= end && pos <= end; j++) {
				var a = Math.max(tints[j][0], pos), b = Math.min(tints[j][1], end);
				if (b < a) { continue; }
				if (a > pos) { html += esc(sliceChars(chars, pos - start, a - start)); }
				html += "<span class=\"s" + tints[j][2] + "\">" + esc(sliceChars(chars, a - start, b - start + 1)) + "</span>";
				pos = b + 1;
			}
			if (pos <= end) { html += esc(sliceChars(chars, pos - start, n)); }
		}
		parts.push("<div class=\"l\" data-n=\"" + (i + 1) + "\">" + html + "</div>");
		numbers.push(i + 1);
	}
	linesEl.innerHTML = parts.join("");
	document.getElementById("gutter").textContent = numbers.join("\n");
}
// Vertical geometry, the same integer maths as MMCFlameLayout class>>subBoxTopOf:height:slot:count: : a line is cut into count equal slices, a box is 90 % of its slice, centred in it.
function sliceTop(line, slot, count) {
	return (line - 1) * L.lineHeight + Math.floor(L.lineHeight * slot / count);
}
function boxEdges(line, slot, count) {
	var top = sliceTop(line, slot, count), h = sliceTop(line, slot + 1, count) - top;
	var bh = Math.min(Math.max(Math.floor(h * 9 / 10), 1), Math.max(h, 1));
	var t = top + Math.floor((h - bh) / 2);
	return [t, t + bh];
}
function frameBox(f) {
	var a = boxEdges(f.firstLine, f.firstLineSlot, f.firstLineCount);
	var b = boxEdges(f.lastLine, f.lastLineSlot, f.lastLineCount);
	return "top:" + a[0] + "px;height:" + Math.max(b[1] - a[0], 1) + "px";
}
// The band of the lines of a frame in the code: whole lines, not the (sub-line) box of the flame.
function lineBand(f) {
	return "top:" + ((f.firstLine - 1) * L.lineHeight) + "px;height:" + ((f.lastLine - f.firstLine + 1) * L.lineHeight) + "px";
}
function renderFlame() {
	var html = [];
	frames.forEach(function (f, k) {
		var e = entityOf(f);
		html.push("<div class=\"f" + (f.leaf ? " leaf" : "") + "\" data-i=\"" + k + "\" style=\"left:calc(var(--colw) * " + (f.column - 1) + ");" + frameBox(f)
			+ ";background:" + f.color + ";color:" + textColorFor(f.color) + "\"><span class=\"n\">" + esc(e ? e.short : "?") + "</span></div>");
	});
	var seen = {};
	frames.forEach(function (f) {
		var key = f.column + ":" + f.groupFirstLine;
		if (!f.grouped || seen[key]) { return; }
		seen[key] = true;
		html.push("<div class=\"g\" style=\"left:calc(var(--colw) * " + (f.column - 1) + ");top:" + ((f.groupFirstLine - 1) * L.lineHeight) + "px;height:" + ((f.groupLastLine - f.groupFirstLine + 1) * L.lineHeight) + "px\"></div>");
	});
	flameEl.innerHTML = html.join("");
	frameEls = Array.prototype.slice.call(flameEl.children, 0, frames.length);
}
function statusText() {
	var parts = [];
	if (emphasized !== null) {
		var e = entities[emphasized], n = frames.filter(function (f) { return f.entity === emphasized; }).length;
		parts.push("Highlighted: " + e.name + " (" + e.type + ", " + n + (n === 1 ? " region)" : " regions)"));
	}
	if (cursorLine > 0) { parts.push("Line " + cursorLine); }
	return parts.join(" - ");
}
function update() {
	var marks = [];
	frames.forEach(function (f, k) {
		var alpha = 1, accent = false;
		if (emphasized !== null) {
			accent = f.entity === emphasized;
			alpha = accent ? 1 : L.dimmedAlpha;
		} else if (covering !== null) {
			alpha = covering[k] ? 1 : L.cursorAlpha;
			accent = k === deepest;
		}
		frameEls[k].style.opacity = alpha === 1 ? "" : String(alpha);
		frameEls[k].classList.toggle("acc", accent);
		if (emphasized !== null && accent) { marks.push("<div class=\"m\" style=\"" + lineBand(f) + "\"></div>"); }
	});
	marksEl.innerHTML = marks.join("");
	statusEl.textContent = statusText();
}
function setColumnWidth(w) {
	colw = w;
	root.style.setProperty("--colw", w + "px");
	flameEl.classList.toggle("names", w >= L.labelFontHeight + 2);
	document.getElementById("colwValue").textContent = w + " px";
}
'
]

{ #category : 'data' }
MMCLayerHtmlExporter >> cssColorFor: aColor [
	"Answer aColor as CSS: #rrggbb when opaque, else rgba(r,g,b,alpha)."

	| alpha |
	alpha := aColor alpha.
	alpha >= 1 ifTrue: [ ^ '#' , aColor asHexString asLowercase ].
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: 'rgba(';
				  print: (aColor red * 255) rounded;
				  nextPut: $,;
				  print: (aColor green * 255) rounded;
				  nextPut: $,;
				  print: (aColor blue * 255) rounded;
				  nextPut: $,;
				  print: (alpha * 100) rounded / 100.0;
				  nextPut: $) ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> dataStructure [
	"Answer the pure data (Dictionary, Array, String, Number, Boolean, nil) describing the layered view, the same one as the Layers tab of Pharo: model, file, metricsText, size, lineCount, metrics, theme, layout (line height, column width...), summary (columns and rows of the table), types and depths (the legend), entities (name, short, type), frames (the rectangles of the vertical flame diagram, computed by MMCFlameLayout), tintStyles and tints (the background of the text: [first, last, index in tintStyles]), lines and lineStarts (the text, line by line)."

	| data |
	data := Dictionary new.
	data
		at: 'model' put: modelName;
		at: 'file' put: fileName;
		at: 'metricsText' put: metricsText;
		at: 'size' put: profile size;
		at: 'lineCount' put: fileCoverage lineCount;
		at: 'metrics' put: self metricsData;
		at: 'theme' put: self themeData;
		at: 'layout' put: self layoutData;
		at: 'summary' put: self summaryData;
		at: 'types' put: self typesData;
		at: 'depths' put: self depthsData;
		at: 'entities' put: self entitiesData;
		at: 'frames' put: self framesData;
		at: 'tintStyles' put: self tintStylesData;
		at: 'tints' put: self tintsData;
		at: 'lines' put: self linesData;
		at: 'lineStarts' put: self lineStartsData.
	^ data
]

{ #category : 'export' }
MMCLayerHtmlExporter >> defaultFileReference [
	"Answer the default target: a file in the temporary folder, named after the file."

	^ FileLocator temp / ('mmc-layers-' , self sanitizedName , '.html')
]

{ #category : 'data' }
MMCLayerHtmlExporter >> depthsData [
	"Answer the depth part of the legend: one Dictionary (depth, color) per depth from 1 to the maximum depth (6 at most), like the legend of the Layers tab."

	^ (1 to: (profile maxDepth min: 6)) collect: [ :depth |
			  Dictionary new
				  at: 'depth' put: depth;
				  at: 'color'
				  put: (self cssColorFor: (self heatColorForDepth: depth));
				  yourself ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> dimmedAlpha: aNumber [
	"Alpha of the frames of the other entities while one is emphasized (MMCCoveragePresenter>>dimmedAlpha)."

	dimmedAlpha := aNumber
]

{ #category : 'data' }
MMCLayerHtmlExporter >> entitiesData [
	"Answer one Dictionary per entity of the frames, in the order of entityTable: name (the mooseName), short (the name written in the rectangle) and type."

	| result |
	result := Array new: self entityTable size.
	self entityTable keysAndValuesDo: [ :entity :index |
			result at: index + 1 put: (Dictionary new
					 at: 'name' put: (self entityNameOf: entity);
					 at: 'short' put: (self shortNameOf: entity);
					 at: 'type'
					 put:
						 (self typeNameOf: entity ifNone: [ entity class name asString ]);
					 yourself) ].
	^ result
]

{ #category : 'data' }
MMCLayerHtmlExporter >> entityNameOf: anEntity [
	"Answer the mooseName of anEntity when it has one, else its displayString. Never fails, even for an entity outside any model."

	anEntity ifNil: [ ^ '' ].
	^ [
		  (anEntity respondsTo: #mooseName)
			  ifTrue: [ anEntity mooseName asString ]
			  ifFalse: [ anEntity displayString ] ]
		  on: Error
		  do: [
				  [ anEntity displayString ]
					  on: Error
					  do: [ anEntity class name ] ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> entityTable [
	"Answer an IdentityDictionary entity -> 0-based index, in the order of the first frame of each entity."

	^ entityTable ifNil: [
			  entityTable := IdentityDictionary new.
			  self flameLayout frames do: [ :frame |
					  frame entity ifNotNil: [ :entity |
						  entityTable at: entity ifAbsentPut: [ entityTable size ] ] ].
			  entityTable ]
]

{ #category : 'export' }
MMCLayerHtmlExporter >> escapedTitle [

	| title |
	title := 'Layers - ' , (fileName ifNil: [ 'file' ]).
	^ (title copyReplaceAll: '&' with: '&amp;')
		  copyReplaceAll: '<'
		  with: '&lt;'
]

{ #category : 'export' }
MMCLayerHtmlExporter >> exportTo: aFileReference [
	"Write the HTML document in aFileReference, in UTF-8, and answer it."

	aFileReference ensureDelete.
	aFileReference parent ensureCreateDirectory.
	aFileReference
		writeStreamEncoded: 'utf-8'
		do: [ :stream | stream nextPutAll: self htmlString ].
	^ aFileReference
]

{ #category : 'data' }
MMCLayerHtmlExporter >> flameLayout [
	"Answer the MMCFlameLayout of the profile, the one of the diagram of the Layers tab (lines of the characters of the file)."

	^ flameLayout ifNil: [
			  | lineCount |
			  lineCount := fileCoverage lineCount max: 1.
			  flameLayout := MMCFlameLayout
				                 profile: profile
				                 lineCount: lineCount
				                 lineOf: [ :position |
					                 ((fileCoverage lineOf: position) ifNil: [ 1 ])
						                 min: lineCount ] ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> framesData [
	"Answer one Dictionary per frame of the flame layout (the rectangles of the diagram): column (1 for the outermost nesting, the leftmost), firstLine, lastLine, first and last (the interval of characters), characters, depth (the column), leaf, subSlot and subSlotCount (the lane of the frame in its group and the number of lanes of the group, informative: see MMCFlameFrame>>subSlot), firstLineSlot/firstLineCount and lastLineSlot/lastLineCount (the slice of the frame in its first, resp. last, line, cut into count equal slices from the top, the top, resp. the bottom, of the frame is in that slice; 0 of 1 when the frame is alone on the line), grouped, groupFirstLine and groupLastLine (the frame shares a line with another one: the dashed outline of its group spans these lines; the lines of the frame itself when it is alone), entity (index in entities, nil without entity) and color (the color of the type, see hexColorForType:depth:). The order is the one of MMCFlameLayout>>frames."

	^ self flameLayout frames collect: [ :frame |
			  Dictionary new
				  at: 'column' put: frame column;
				  at: 'firstLine' put: frame firstLine;
				  at: 'lastLine' put: frame lastLine;
				  at: 'first' put: frame interval first;
				  at: 'last' put: frame interval last;
				  at: 'characters' put: frame characterCount;
				  at: 'depth' put: frame depth;
				  at: 'leaf' put: frame isLeaf;
				  at: 'subSlot' put: frame subSlot;
				  at: 'subSlotCount' put: frame subSlotCount;
				  at: 'firstLineSlot' put: frame firstLineSlot;
				  at: 'firstLineCount' put: frame firstLineCount;
				  at: 'lastLineSlot' put: frame lastLineSlot;
				  at: 'lastLineCount' put: frame lastLineCount;
				  at: 'grouped' put: frame isGrouped;
				  at: 'groupFirstLine' put: frame groupFirstLine;
				  at: 'groupLastLine' put: frame groupLastLine;
				  at: 'entity'
				  put:
					  (frame entity ifNotNil: [ :entity |
							   self entityTable at: entity ]);
				  at: 'color' put: (self
						   hexColorForType: (self typeNameOf: frame entity)
						   depth: frame column - 1);
				  yourself ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> heatColorBlock: aBlock [
	"aBlock answers the Color of a depth (MMCCoveragePresenter>>heatColorForDepth:)."

	heatColorBlock := aBlock
]

{ #category : 'data' }
MMCLayerHtmlExporter >> heatColorForDepth: aDepth [
	"From yellow (depth 1) to red (depth 6 and more): the one of the Layers tab (MMCCoveragePresenter>>heatColorForDepth:), given by heatColorBlock, else the shared rule of MMCFlameRuler class>>heatColorForDepth:."

	heatColorBlock ifNotNil: [ ^ heatColorBlock value: aDepth ].
	^ MMCFlameRuler heatColorForDepth: aDepth
]

{ #category : 'data' }
MMCLayerHtmlExporter >> hexColorForType: aTypeName depth: aDepth [
	"Answer the palette color as #rrggbb (a neutral gray without palette)."

	| color |
	color := palette
		         ifNil: [ Color gray ]
		         ifNotNil: [ palette colorForType: aTypeName depth: aDepth ].
	^ '#' , color asHexString asLowercase
]

{ #category : 'export' }
MMCLayerHtmlExporter >> htmlString [
	"Answer the whole HTML document (LF line ends): CSS and JavaScript inline, the JSON data in the script element with id data, no external resource."

	| html |
	html := self normalizedLines: self class htmlTemplate.
	html := html copyReplaceAll: '{{TITLE}}' with: self escapedTitle.
	html := html
		        copyReplaceAll: '{{CSS}}'
		        with: (self normalizedLines: self class cssSource).
	html := html
		        copyReplaceAll: '{{JS}}'
		        with: (self normalizedLines: self class javascriptSource).
	^ html copyReplaceAll: '{{JSON}}' with: self jsonString
]

{ #category : 'export' }
MMCLayerHtmlExporter >> jsonString [
	"Answer the data as JSON, safe to embed in a script element: non ASCII characters (so U+2028 and U+2029) are written as unicode escapes, '</' becomes '<\/' (so a closing script tag cannot end the element) and '<!--' loses its bang."

	| json |
	json := String streamContents: [ :stream |
			        (NeoJSONWriter on: stream)
				        asciiOnly: true;
				        nextPut: self dataStructure ].
	json := json copyReplaceAll: '</' with: '<\/'.
	^ json copyReplaceAll: '<!--' with: '<\' , 'u0021--'
]

{ #category : 'data' }
MMCLayerHtmlExporter >> layoutData [
	"Answer the geometry shared by the text and the flame diagram: lineHeight and fontSize of the text in pixels, columnWidth (the default one of the flame diagram), columnCount and lineCount (of the layout), labelFontHeight (the names are written in the columns at least labelFontHeight + 2 wide), dimmedAlpha (the other entities while one is emphasized) and cursorAlpha (the frames not covering the line of the cursor)."

	| layout |
	layout := self flameLayout.
	^ Dictionary new
		  at: 'lineHeight' put: MMCFontMetrics lineHeight;
		  at: 'fontSize'
		  put: (StandardFonts codeFont height * 0.82) rounded;
		  at: 'columnWidth' put: MMCFlameLayout defaultColumnWidth;
		  at: 'columnCount' put: layout columnCount;
		  at: 'lineCount' put: layout lineCount;
		  at: 'labelFontHeight' put: StandardFonts defaultFont height;
		  at: 'dimmedAlpha' put: dimmedAlpha;
		  at: 'cursorAlpha' put: 0.55;
		  yourself
]

{ #category : 'data' }
MMCLayerHtmlExporter >> lineStartsData [
	"Answer the 1-based position of the first character of each line (the lines of linesData), to place the intervals of characters."

	fileCoverage isReadable ifFalse: [ ^ #(  ) ].
	^ (1 to: fileCoverage lineCount) collect: [ :number |
		  (fileCoverage lineInterval: number) first ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> linesData [
	"Answer the lines of the text, without their line break, one String per line."

	| text |
	fileCoverage isReadable ifFalse: [ ^ #(  ) ].
	text := fileCoverage text.
	^ (1 to: fileCoverage lineCount) collect: [ :number |
			  | interval |
			  interval := fileCoverage lineInterval: number.
			  interval isEmpty
				  ifTrue: [ '' ]
				  ifFalse: [ text copyFrom: interval first to: interval last ] ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> metricsData [

	| metrics |
	metrics := Dictionary new.
	metrics
		at: 'totalSurface' put: profile totalSurface;
		at: 'maxDepth' put: profile maxDepth;
		at: 'meanDepth' put: (self rounded: profile meanDepth);
		at: 'finePercentage' put: (self rounded: profile finePercentage);
		at: 'fineSignificantPercentage'
		put: (self rounded: profile fineSignificantPercentage);
		at: 'coveredPercentage'
		put: (self rounded: profile coveredPercentage).
	^ metrics
]

{ #category : 'export' }
MMCLayerHtmlExporter >> normalizedLines: aString [
	"Answer aString with LF line ends only."

	^ (aString copyReplaceAll: String crlf with: String lf)
		  copyReplaceAll: String cr
		  with: String lf
]

{ #category : 'data' }
MMCLayerHtmlExporter >> rounded: aNumber [
	"Answer aNumber with two decimals, nil stays nil."

	^ aNumber ifNotNil: [ (aNumber * 100) rounded / 100.0 ]
]

{ #category : 'export' }
MMCLayerHtmlExporter >> sanitizedName [
	"Answer the file name reduced to letters, digits, dot, dash and underscore."

	| name |
	name := (fileName ifNil: [ '' ]) asString collect: [ :each |
			        (each isLetter and: [ each asInteger < 128 ])
			        | each isDigit | (each = $.) | (each = $-) | (each = $_)
				        ifTrue: [ each ]
				        ifFalse: [ $_ ] ].
	^ name isEmpty
		  ifTrue: [ 'file' ]
		  ifFalse: [ name ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> setFileCoverage: aFileCoverage palette: aPalette fileName: aFileName modelName: aModelName metricsText: aMetricsText [

	fileCoverage := aFileCoverage.
	palette := aPalette.
	fileName := aFileName.
	modelName := aModelName.
	metricsText := aMetricsText.
	dimmedAlpha := 0.25.
	profile := aFileCoverage layerProfile
]

{ #category : 'data' }
MMCLayerHtmlExporter >> shortNameOf: anEntity [
	"Answer the name written in the rectangle of anEntity: its name, else its full name."

	| name |
	anEntity ifNil: [ ^ '?' ].
	name := [ anEntity name ]
		        on: Error
		        do: [ :error | nil ].
	^ (name isString and: [ name notEmpty ])
		  ifTrue: [ name asString ]
		  ifFalse: [ self entityNameOf: anEntity ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> summaryData [
	"Answer the table of the layered figures like the one of the Layers tab: columns and rows (one Array of strings per scope, see MMCLayerSummaryFormatter class>>rowFor:scope:files:)."

	| rows |
	rows := summaryRows ifNil: [
			        { (MMCLayerSummaryFormatter
				         rowFor: profile
				         scope: 'Current file'
				         files: '') } ].
	^ Dictionary new
		  at: 'columns'
		  put:
			  (MMCLayersPresenter summaryColumns collect: #asString) asArray;
		  at: 'rows'
		  put:
			  (rows collect: [ :row | (row collect: #asString) asArray ])
				  asArray;
		  yourself
]

{ #category : 'data' }
MMCLayerHtmlExporter >> summaryRows: aCollection [
	"Give the rows of the summary table (Arrays of strings, see MMCCoveragePresenter>>layeredSummaryRows). Without rows, the table has only the one of the current file."

	summaryRows := aCollection
]

{ #category : 'data' }
MMCLayerHtmlExporter >> textColor [

	^ palette ifNil: [ Color black ] ifNotNil: [ palette textColor ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> themeData [
	"Answer the colors of the page: name (dark or light, the one of the palette), background, foreground and accent (the color of the text of the palette, for the heavy borders)."

	| isDark |
	isDark := palette notNil and: [ palette theme == #dark ].
	^ Dictionary new
		  at: 'name' put: (isDark
				   ifTrue: [ 'dark' ]
				   ifFalse: [ 'light' ]);
		  at: 'background' put: (isDark
				   ifTrue: [ '#1d2436' ]
				   ifFalse: [ '#ffffff' ]);
		  at: 'foreground' put: (isDark
				   ifTrue: [ '#e6e9f0' ]
				   ifFalse: [ '#1d2330' ]);
		  at: 'accent' put: (self cssColorFor: self textColor);
		  yourself
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintColorBlock: aBlock [
	"aBlock answers the translucent Color of the background of a MMCLayerTint (MMCCoveragePresenter>>layerTintColorFor:)."

	tintColorBlock := aBlock
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintColorFor: aTint [
	"The translucent background color of the text of aTint: the one of the Layers tab (MMCCoveragePresenter>>layerTintColorFor:), given by tintColorBlock, else the same rule: the uncovered color for the depth 0, else the heat color of the depth, more opaque when fine."

	tintColorBlock ifNotNil: [ ^ tintColorBlock value: aTint ].
	aTint depth = 0 ifTrue: [ ^ self uncoveredColor alpha: 0.35 ].
	^ (self heatColorForDepth: aTint depth) alpha: (aTint isFine
			   ifTrue: [ 0.6 ]
			   ifFalse: [ 0.35 ])
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintPlan [

	^ tintPlan ifNil: [ tintPlan := MMCLayerTintPlan for: profile ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintStyleIndexes [
	"Answer a Dictionary key of tint (see tintStyleKeyOf:) -> 0-based index in tintStylesData."

	| indexes |
	indexes := Dictionary new.
	self tintStyleTints doWithIndex: [ :tint :index |
		indexes at: (self tintStyleKeyOf: tint) put: index - 1 ].
	^ indexes
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintStyleKeyOf: aTint [
	"Answer an integer identifying the depth and the fineness of aTint (the key of the colors of the Layers tab)."

	^ aTint depth * 2 + (aTint isFine
		   ifTrue: [ 1 ]
		   ifFalse: [ 0 ])
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintStyleTints [
	"Answer one tint for each style (depth, fineness), sorted by key."

	| byKey |
	byKey := Dictionary new.
	self tintPlan tints do: [ :tint |
		byKey at: (self tintStyleKeyOf: tint) ifAbsentPut: [ tint ] ].
	^ (byKey keys sorted collect: [ :key | byKey at: key ]) asArray
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintStylesData [
	"Answer the styles of the tints, one Dictionary per depth and fineness met: depth, fine, color (CSS, translucent: the background of the text) and underline (CSS color of the underline of the fine ones, nil for the others)."

	^ self tintStyleTints collect: [ :tint |
			  Dictionary new
				  at: 'depth' put: tint depth;
				  at: 'fine' put: tint isFine;
				  at: 'color' put: (self cssColorFor: (self tintColorFor: tint));
				  at: 'underline' put: (tint isFine ifTrue: [
							   self cssColorFor: (self underlineColorFor: tint) ]);
				  yourself ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> tintsData [
	"Answer the background of the text, in increasing order of characters and covering the whole text: one Array [first, last, index in tintStyles] per tint of the tint plan (see MMCLayerTintPlan)."

	| indexes |
	indexes := self tintStyleIndexes.
	^ self tintPlan tints collect: [ :tint |
			  {
				  tint interval first.
				  tint interval last.
				  (indexes at: (self tintStyleKeyOf: tint)) } ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> typeNameOf: anEntity [
	"Answer the type name of anEntity as a String, nil without entity."

	^ anEntity ifNotNil: [
			  (MMCTypeName ofClass: anEntity class) ifNotNil: [ :name |
				  name asString ] ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> typeNameOf: anEntity ifNone: aBlock [
	"Answer the type name of anEntity, the value of aBlock when it has none."

	^ (self typeNameOf: anEntity) ifNil: [ aBlock value ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> typesData [
	"Answer the types present in the file, sorted by name, with their legend color (depth 0)."

	| names |
	names := Set new.
	profile segments do: [ :each |
			each finestRegion ifNotNil: [ :region |
				(self typeNameOf: region entity) ifNotNil: [ :name |
					names add: name ] ] ].
	profile bandRows do: [ :band |
			band do: [ :association |
					(self typeNameOf: association key entity) ifNotNil: [ :name |
						names add: name ] ] ].
	^ names asArray sorted collect: [ :name |
			  Dictionary new
				  at: 'name' put: name;
				  at: 'color' put: (self hexColorForType: name depth: 0);
				  yourself ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> uncoveredColor [

	^ palette ifNil: [ Color red ] ifNotNil: [ palette uncoveredColor ]
]

{ #category : 'data' }
MMCLayerHtmlExporter >> underlineColorBlock: aBlock [
	"aBlock answers the Color of the underline of a fine MMCLayerTint (MMCCoveragePresenter>>layerUnderlineColorFor:)."

	underlineColorBlock := aBlock
]

{ #category : 'data' }
MMCLayerHtmlExporter >> underlineColorFor: aTint [
	"The underline of a fine tint: the one of the Layers tab (MMCCoveragePresenter>>layerUnderlineColorFor:), given by underlineColorBlock, else the text color of the palette."

	underlineColorBlock ifNotNil: [ ^ underlineColorBlock value: aTint ].
	^ self textColor alpha: 0.75
]
