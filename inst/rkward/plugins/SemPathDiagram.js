// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    var obj = getValue("path_obj");
    var what = getValue("path_what");
    var layout = getValue("path_layout");
    var res = (getValue("path_res") == "1") ? "TRUE" : "FALSE";
    var ints = (getValue("path_int") == "1") ? "TRUE" : "FALSE";
    var fade = (getValue("path_fade") == "1") ? "TRUE" : "FALSE";
    
    var cmd = "";
    
    if (obj != "") {
        cmd = "semPlot::semPaths(" + obj + ", " +
              "whatLabels = \"" + what + "\", " +
              "layout = \"" + layout + "\", " +
              "residuals = " + res + ", " +
              "intercepts = " + ints + ", " +
              "fade = " + fade + ", " +
              "edge.label.cex = 1.0, " +
              "style = \"lisrel\")";
    }
  
    if (cmd != "") {
        echo("print(" + cmd + ")\n");
    }
  
}

function preprocess(is_preview){
	// add requirements etc. here
	if(is_preview) {
		echo("if(!base::require(lavaan)){stop(" + i18n("Preview not available, because package lavaan is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(lavaan)\n");
	}	if(is_preview) {
		echo("if(!base::require(semPlot)){stop(" + i18n("Preview not available, because package semPlot is not installed or cannot be loaded.") + ")}\n");
	} else {
		echo("require(semPlot)\n");
	}
}

function calculate(is_preview){
	// read in variables from dialog


	// the R code to be evaluated
// No object to save
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("SemPathDiagram results")).print();	
	}
    var obj = getValue("path_obj");
    var what = getValue("path_what");
    var layout = getValue("path_layout");
    var res = (getValue("path_res") == "1") ? "TRUE" : "FALSE";
    var ints = (getValue("path_int") == "1") ? "TRUE" : "FALSE";
    var fade = (getValue("path_fade") == "1") ? "TRUE" : "FALSE";
    
    var cmd = "";
    
    if (obj != "") {
        cmd = "semPlot::semPaths(" + obj + ", " +
              "whatLabels = \"" + what + "\", " +
              "layout = \"" + layout + "\", " +
              "residuals = " + res + ", " +
              "intercepts = " + ints + ", " +
              "fade = " + fade + ", " +
              "edge.label.cex = 1.0, " +
              "style = \"lisrel\")";
    }
  
    if (cmd != "") {
        echo("rk.header(\"SEM Path Diagram\", level=3);\n");
        echo("rk.graph.on()\n");
        echo("print(" + cmd + ")\n");
        echo("rk.graph.off()\n");
    }
  

}

