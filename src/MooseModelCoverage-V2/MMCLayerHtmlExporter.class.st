"
I export the layered coverage view of one file as a single self-contained HTML document (inline CSS and JavaScript, no external dependency, the data in a JSON script element). My pure logic (dataStructure, jsonString, htmlString, exportTo:) uses no Morph and no World, so it is testable headless. The JavaScript draws an icicle chart on a canvas: X is the character position, Y the nesting row, colors come from the palette by type, leaves have a stronger border; a band below shows the nesting depth per character and the fine coverage.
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
		'textPreviewSize',
		'profile'
	],
	#category : 'MooseModelCoverage-V2',
	#package : 'MooseModelCoverage-V2'
}

{ #category : 'templates' }
MMCLayerHtmlExporter class >> cssSource [
	"Answer the style sheet; the theme follows prefers-color-scheme."

	^ ':root { --bg: #ffffff; --fg: #1d2330; --muted: #5d6677; --leaf: #000000; --line: #c9cfdb; --panel: #f3f5f9; }
@media (prefers-color-scheme: dark) {
	:root { --bg: #14171f; --fg: #e4e8f0; --muted: #98a2b5; --leaf: #ffffff; --line: #3a4252; --panel: #1d222d; }
}
* { box-sizing: border-box; }
body { margin: 0; padding: 12px 16px; background: var(--bg); color: var(--fg); font: 14px/1.4 system-ui, -apple-system, "Segoe UI", sans-serif; }
h1 { font-size: 18px; margin: 0; word-break: break-all; }
#model { color: var(--muted); margin-bottom: 8px; }
.metrics { display: flex; flex-wrap: wrap; gap: 8px; margin: 8px 0; }
.metric { background: var(--panel); border: 1px solid var(--line); border-radius: 6px; padding: 4px 10px; min-width: 110px; }
.metric b { display: block; font-size: 16px; }
.metric span { color: var(--muted); font-size: 12px; }
pre { margin: 4px 0 10px; white-space: pre-wrap; color: var(--muted); font-size: 12px; }
#controls { display: flex; align-items: center; gap: 6px; margin-bottom: 6px; }
button { background: var(--panel); color: var(--fg); border: 1px solid var(--line); border-radius: 4px; padding: 2px 10px; cursor: pointer; font: inherit; }
button:focus-visible { outline: 2px solid #3b82f6; }
#status { color: var(--muted); font-size: 12px; margin-left: 8px; }
#chartBox { width: 100%; border: 1px solid var(--line); background: var(--bg); overflow: hidden; }
canvas { display: block; cursor: grab; }
canvas.dragging { cursor: grabbing; }
#empty { padding: 24px; border: 1px dashed var(--line); color: var(--muted); text-align: center; font-size: 16px; }
.legend { display: flex; flex-wrap: wrap; gap: 4px 14px; margin: 8px 0; }
.legend .item { display: inline-flex; align-items: center; gap: 5px; font-size: 12px; }
.legend .swatch { width: 12px; height: 12px; border: 1px solid var(--line); display: inline-block; }
.hint { color: var(--muted); font-size: 12px; }
#tooltip { position: fixed; z-index: 10; pointer-events: none; max-width: 520px; background: var(--panel); color: var(--fg); border: 1px solid var(--line); border-radius: 6px; padding: 6px 9px; font-size: 12px; white-space: pre-wrap; word-break: break-all; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.3); }
[hidden] { display: none !important; }
'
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

{ #category : 'templates' }
MMCLayerHtmlExporter class >> htmlTemplate [
	"Answer the HTML document with the placeholders {{TITLE}}, {{CSS}}, {{JSON}} and {{JS}}."

	^ '<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{TITLE}}</title>
<style>
{{CSS}}
</style>
</head>
<body>
<header>
<h1 id="file"></h1>
<div id="model"></div>
<div id="metrics" class="metrics"></div>
<pre id="metricsText"></pre>
</header>
<main>
<div id="empty" hidden>no covered region</div>
<div id="controls">
<button id="zoomIn" type="button" title="Zoom in">+</button>
<button id="zoomOut" type="button" title="Zoom out">-</button>
<button id="reset" type="button" title="Show the whole file">Reset zoom</button>
<span id="status" aria-live="polite"></span>
</div>
<div id="chartBox">
<canvas id="chart" role="img" aria-label="Layered coverage chart: rows are nesting levels, the horizontal axis is the character position of the file, the band below is the nesting depth per character">Layered coverage chart (canvas not supported by this browser).</canvas>
</div>
<div id="legend" class="legend"></div>
<p class="hint">Wheel: zoom. Drag: pan. Click a region: highlight its entity (click again or on the background to clear). Double click: reset zoom. Thick border: leaf region. Band: nesting depth per character (cold = shallow, hot = deep); green strip: fine coverage.</p>
</main>
<div id="tooltip" role="tooltip" hidden></div>
<script type="application/json" id="data">{{JSON}}</script>
<script>
{{JS}}
</script>
</body>
</html>
'
]

{ #category : 'templates' }
MMCLayerHtmlExporter class >> javascriptDrawing [
	"Answer the JavaScript drawing functions (inside the function of javascriptSource)."

	^ 'var colors = { leaf: "#000000", bg: "#ffffff" };
function dimmed(l) { return selected !== null && l.entityName !== selected; }
function drawLayer(l, scale) {
	var x0 = (l.first - 1 - view.start) * scale, x1 = (l.last - view.start) * scale;
	if (x1 < 0 || x0 > width) { return; }
	var cx0 = Math.max(x0, 0), cx1 = Math.min(x1, width);
	var rw = Math.max(cx1 - cx0, 1), y = l.row * ROW_H;
	ctx.globalAlpha = dimmed(l) ? 0.2 : 1;
	ctx.fillStyle = l.color;
	ctx.fillRect(cx0, y, rw, ROW_H - 1);
	if (rw > 3) {
		ctx.lineWidth = l.isLeaf ? 2 : 1;
		ctx.strokeStyle = l.isLeaf ? colors.leaf : colors.bg;
		ctx.strokeRect(cx0 + 0.5, y + 0.5, rw - 1, ROW_H - 2);
	}
	if (rw > 50) {
		ctx.save();
		ctx.beginPath(); ctx.rect(cx0, y, rw, ROW_H - 1); ctx.clip();
		ctx.fillStyle = textColorFor(l.color);
		ctx.fillText(l.short, cx0 + 4, y + ROW_H / 2);
		ctx.restore();
	}
}
function drawBand(scale) {
	var y0 = bandTop();
	for (var i = 0; i < segments.length; i++) {
		var s = segments[i];
		var x0 = (s.first - 1 - view.start) * scale, x1 = (s.last - view.start) * scale;
		if (x1 < 0 || x0 > width) { continue; }
		var cx0 = Math.max(x0, 0), rw = Math.max(Math.min(x1, width) - cx0, 1);
		ctx.fillStyle = heatColor(s.depth);
		ctx.fillRect(cx0, y0, rw, BAND_H);
		if (s.fine) {
			ctx.fillStyle = "#22a559";
			ctx.fillRect(cx0, y0 + BAND_H + 2, rw, FINE_H);
		}
	}
}
function updateStatus() {
	var a = Math.floor(view.start) + 1, b = Math.min(size, Math.ceil(view.end));
	document.getElementById("status").textContent = "characters " + a + " - " + b + " of " + size;
}
function draw() {
	var h = totalHeight();
	colors = { leaf: css("--leaf"), bg: css("--bg") };
	ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
	ctx.clearRect(0, 0, width, h);
	ctx.font = "12px system-ui, sans-serif";
	ctx.textBaseline = "middle";
	var scale = width / (view.end - view.start);
	for (var i = 0; i < layers.length; i++) { drawLayer(layers[i], scale); }
	ctx.globalAlpha = 1;
	drawBand(scale);
	updateStatus();
}
function resize() {
	width = Math.max(document.getElementById("chartBox").clientWidth, 200);
	dpr = window.devicePixelRatio || 1;
	var h = totalHeight();
	canvas.width = Math.round(width * dpr);
	canvas.height = Math.round(h * dpr);
	canvas.style.width = width + "px";
	canvas.style.height = h + "px";
	draw();
}
'
]

{ #category : 'templates' }
MMCLayerHtmlExporter class >> javascriptEvents [
	"Answer the JavaScript interaction functions: hit test, tooltip, zoom, pan, selection (inside the function of javascriptSource)."

	^ 'function hit(x, y) {
	var c = charAtX(x);
	if (y >= 0 && y < (maxRow + 1) * ROW_H) {
		var row = Math.floor(y / ROW_H);
		var l = row <= maxRow ? findIn(rowIndex[row], c) : null;
		return l ? { kind: "layer", item: l } : null;
	}
	if (y >= bandTop() && y <= bandTop() + BAND_H + FINE_H + 2) {
		var s = findIn(segments, c);
		return s ? { kind: "segment", item: s } : null;
	}
	return null;
}
function describe(h) {
	var it = h.item, n = it.last - it.first + 1, lines = [];
	if (h.kind === "layer") {
		lines.push(it.entityName, "type: " + (it.typeName || "unknown"));
		lines.push("characters " + it.first + " - " + it.last + " (" + n + ")");
		lines.push("lines " + it.firstLine + " - " + it.lastLine);
		lines.push("depth: " + it.depth, "leaf: " + (it.isLeaf ? "yes" : "no"));
	} else {
		lines.push("characters " + it.first + " - " + it.last + " (" + n + ")");
		lines.push("depth: " + it.depth, "fine coverage: " + (it.fine ? "yes" : "no"));
	}
	return lines.join("\n");
}
function showTip(e) {
	var rect = canvas.getBoundingClientRect(), h = hit(e.clientX - rect.left, e.clientY - rect.top);
	if (!h || dragging) { tip.hidden = true; return; }
	tip.textContent = describe(h);
	tip.hidden = false;
	tip.style.left = Math.min(e.clientX + 14, window.innerWidth - tip.offsetWidth - 8) + "px";
	tip.style.top = Math.min(e.clientY + 14, window.innerHeight - tip.offsetHeight - 8) + "px";
}
function zoomAt(x, factor) {
	var span = view.end - view.start, pos = view.start + x * span / width;
	var next = Math.max(Math.min(size, 20), Math.min(size, span * factor));
	view.start = pos - (x / width) * next;
	view.end = view.start + next;
	clampView(); draw();
}
canvas.addEventListener("wheel", function (e) {
	e.preventDefault();
	zoomAt(e.clientX - canvas.getBoundingClientRect().left, e.deltaY < 0 ? 0.8 : 1.25);
}, { passive: false });
canvas.addEventListener("mousedown", function (e) {
	dragging = { x: e.clientX, start: view.start, span: view.end - view.start, moved: false };
	canvas.classList.add("dragging");
});
window.addEventListener("mousemove", function (e) {
	if (!dragging) { return; }
	var dx = e.clientX - dragging.x;
	if (Math.abs(dx) > 3) { dragging.moved = true; }
	view.start = dragging.start - dx * dragging.span / width;
	view.end = view.start + dragging.span;
	clampView(); draw();
});
window.addEventListener("mouseup", function (e) {
	if (!dragging) { return; }
	var moved = dragging.moved, rect = canvas.getBoundingClientRect();
	dragging = null;
	canvas.classList.remove("dragging");
	if (moved) { return; }
	var h = hit(e.clientX - rect.left, e.clientY - rect.top);
	selected = (h && h.kind === "layer" && h.item.entityName !== selected) ? h.item.entityName : null;
	draw();
});
canvas.addEventListener("mousemove", showTip);
canvas.addEventListener("mouseleave", function () { tip.hidden = true; });
'
]

{ #category : 'templates' }
MMCLayerHtmlExporter class >> javascriptHeader [
	"Answer the JavaScript building the header (metrics) and the legend, and starting the chart (inside the function of javascriptSource)."

	^ 'function element(tag, className, text) {
	var e = document.createElement(tag);
	if (className) { e.className = className; }
	if (text !== undefined) { e.textContent = text; }
	return e;
}
function renderHeader() {
	var m = data.metrics;
	document.getElementById("file").textContent = data.file || "";
	document.getElementById("model").textContent = data.model ? "Model: " + data.model : "";
	document.getElementById("metricsText").textContent = data.metricsText || "";
	var box = document.getElementById("metrics");
	[["Characters", size], ["Lines", data.lineCount], ["Covered", fmt(m.coveredPercentage, "%")],
	 ["Total surface", m.totalSurface], ["Max depth", m.maxDepth], ["Mean depth", fmt(m.meanDepth)],
	 ["Fine coverage", fmt(m.finePercentage, "%")], ["Fine significant", fmt(m.fineSignificantPercentage, "%")]
	].forEach(function (p) {
		var d = element("div", "metric");
		d.appendChild(element("b", "", String(p[1])));
		d.appendChild(element("span", "", p[0]));
		box.appendChild(d);
	});
}
function renderLegend() {
	var box = document.getElementById("legend");
	data.types.forEach(function (t) {
		var item = element("span", "item"), sw = element("span", "swatch");
		sw.style.background = t.color;
		item.appendChild(sw);
		item.appendChild(element("span", "", t.name));
		box.appendChild(item);
	});
}
function start() {
	renderHeader();
	renderLegend();
	if (layers.length === 0) {
		document.getElementById("empty").hidden = false;
		document.getElementById("chartBox").hidden = true;
		document.getElementById("controls").hidden = true;
		return;
	}
	document.getElementById("zoomIn").addEventListener("click", function () { zoomAt(width / 2, 0.5); });
	document.getElementById("zoomOut").addEventListener("click", function () { zoomAt(width / 2, 2); });
	document.getElementById("reset").addEventListener("click", function () { view.start = 0; view.end = Math.max(size, 1); draw(); });
	canvas.addEventListener("dblclick", function () { view.start = 0; view.end = Math.max(size, 1); draw(); });
	window.addEventListener("resize", resize);
	if (window.matchMedia) {
		var mq = window.matchMedia("(prefers-color-scheme: dark)");
		if (mq.addEventListener) { mq.addEventListener("change", draw); }
	}
	resize();
}
'
]

{ #category : 'templates' }
MMCLayerHtmlExporter class >> javascriptHelpers [
	"Answer the JavaScript state and helper functions (inside the function of javascriptSource)."

	^ 'var data = JSON.parse(document.getElementById("data").textContent);
var layers = data.layers, segments = data.segments, size = data.size;
var canvas = document.getElementById("chart"), ctx = canvas.getContext("2d");
var tip = document.getElementById("tooltip");
var ROW_H = 20, BAND_H = 26, FINE_H = 6, GAP = 10;
var view = { start: 0, end: Math.max(size, 1) };
var selected = null, width = 300, dpr = 1, dragging = null;
var rowIndex = [], maxRow = -1;
layers.forEach(function (l) { if (l.row > maxRow) { maxRow = l.row; } });
for (var r = 0; r <= maxRow; r++) { rowIndex.push([]); }
layers.forEach(function (l) {
	var base = l.entityName.split("(")[0];
	l.short = base.split(/::|[.]/).pop() || base;
	rowIndex[l.row].push(l);
});
rowIndex.forEach(function (a) { a.sort(function (p, q) { return p.first - q.first || q.last - p.last; }); });
segments.sort(function (p, q) { return p.first - q.first; });
function css(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
function isDark() { return !!(window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches); }
function lastAtOrBefore(arr, c) {
	var lo = 0, hi = arr.length - 1, res = -1;
	while (lo <= hi) {
		var mid = (lo + hi) >> 1;
		if (arr[mid].first <= c) { res = mid; lo = mid + 1; } else { hi = mid - 1; }
	}
	return res;
}
function findIn(arr, c) {
	var i = lastAtOrBefore(arr, c), n = 0;
	while (i >= 0 && n < 32) {
		if (arr[i].last >= c) { return arr[i]; }
		i--; n++;
	}
	return null;
}
function textColorFor(hex) {
	var n = parseInt(hex.slice(1), 16);
	var lum = 0.299 * (n >> 16) + 0.587 * ((n >> 8) & 255) + 0.114 * (n & 255);
	return lum > 150 ? "#111111" : "#ffffff";
}
function heatColor(depth) {
	var t = Math.min(1, depth / Math.max(1, data.metrics.maxDepth));
	return "hsl(" + Math.round(210 - 210 * t) + ",70%," + (isDark() ? "45%" : "55%") + ")";
}
function fmt(v, suffix) {
	if (v === null || v === undefined) { return "n/a"; }
	return (Math.round(v * 10) / 10) + (suffix || "");
}
function bandTop() { return (maxRow + 1) * ROW_H + GAP; }
function totalHeight() { return bandTop() + BAND_H + FINE_H + 6; }
function charAtX(x) { return Math.floor(view.start + x * (view.end - view.start) / width) + 1; }
function clampView() {
	var span = view.end - view.start;
	if (view.start < 0) { view.start = 0; view.end = span; }
	if (view.end > size) { view.end = size; view.start = size - span; }
}
'
]

{ #category : 'templates' }
MMCLayerHtmlExporter class >> javascriptSource [
	"Answer the whole JavaScript program, in one function in strict mode."

	^ '(function () {
"use strict";
' , self javascriptHelpers , self javascriptDrawing
	  , self javascriptEvents , self javascriptHeader , 'start();
})();'
]

{ #category : 'data' }
MMCLayerHtmlExporter >> dataStructure [
	"Answer the pure data (Dictionary, Array, String, Number, Boolean, nil) describing the layered view: model, file, size, lineCount, metrics, types, layers, segments, and text when includeText: asked for some."

	| data |
	data := Dictionary new.
	data
		at: 'model' put: modelName;
		at: 'file' put: fileName;
		at: 'metricsText' put: metricsText;
		at: 'size' put: profile size;
		at: 'lineCount' put: fileCoverage lineCount;
		at: 'metrics' put: self metricsData;
		at: 'types' put: self typesData;
		at: 'layers' put: self layersData;
		at: 'segments' put: self segmentsData.
	textPreviewSize > 0 ifTrue: [
			data
				at: 'text'
				put:
				(fileCoverage text first: (textPreviewSize min: profile size)) ].
	^ data
]

{ #category : 'export' }
MMCLayerHtmlExporter >> defaultFileReference [
	"Answer the default target: a file in the temporary folder, named after the file."

	^ FileLocator temp / ('mmc-layers-' , self sanitizedName , '.html')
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

{ #category : 'options' }
MMCLayerHtmlExporter >> includeText: aCharacterCount [
	"Include in the data the first aCharacterCount characters of the file (0, the default, includes no text)."

	textPreviewSize := (aCharacterCount ifNil: [ 0 ]) max: 0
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
MMCLayerHtmlExporter >> layerDataFor: aRegion interval: anInterval row: aRow [

	| entity typeName layer |
	entity := aRegion entity.
	typeName := self typeNameOf: entity.
	layer := Dictionary new.
	layer
		at: 'row' put: aRow;
		at: 'first' put: anInterval first;
		at: 'last' put: anInterval last;
		at: 'firstLine' put: (fileCoverage lineOf: anInterval first);
		at: 'lastLine' put: (fileCoverage lineOf: anInterval last);
		at: 'entityName' put: (self entityNameOf: entity);
		at: 'typeName' put: typeName;
		at: 'isLeaf' put: (profile isLeaf: aRegion);
		at: 'depth' put: aRow + 1;
		at: 'color' put: (self hexColorForType: typeName depth: aRow).
	^ layer
]

{ #category : 'data' }
MMCLayerHtmlExporter >> layersData [
	"Answer one Dictionary per region: row (0 for the outermost nesting), first, last (1-based characters), firstLine, lastLine, entityName, typeName, isLeaf, depth (the nesting depth, row + 1) and color."

	| result |
	result := OrderedCollection new.
	profile bandRows doWithIndex: [ :band :index |
			band do: [ :association |
					result add: (self
							 layerDataFor: association key
							 interval: association value
							 row: index - 1) ] ].
	^ result asArray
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
MMCLayerHtmlExporter >> segmentsData [
	"Answer one Dictionary per segment: first, last, depth, fine."

	^ profile segments collect: [ :each |
			  Dictionary new
				  at: 'first' put: each interval first;
				  at: 'last' put: each interval last;
				  at: 'depth' put: each depth;
				  at: 'fine' put: each isFine;
				  yourself ]
]

{ #category : 'initialization' }
MMCLayerHtmlExporter >> setFileCoverage: aFileCoverage palette: aPalette fileName: aFileName modelName: aModelName metricsText: aMetricsText [

	fileCoverage := aFileCoverage.
	palette := aPalette.
	fileName := aFileName.
	modelName := aModelName.
	metricsText := aMetricsText.
	textPreviewSize := 0.
	profile := aFileCoverage layerProfile
]

{ #category : 'options' }
MMCLayerHtmlExporter >> textPreviewSize [

	^ textPreviewSize
]

{ #category : 'data' }
MMCLayerHtmlExporter >> typeNameOf: anEntity [
	"Answer the type name of anEntity as a String, nil without entity."

	^ anEntity ifNotNil: [
			  (MMCTypeName ofClass: anEntity class) ifNotNil: [ :name |
				  name asString ] ]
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
