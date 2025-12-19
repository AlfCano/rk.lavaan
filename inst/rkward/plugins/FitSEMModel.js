// this code was generated using the rkwarddev package.
// perhaps don't make changes here, but in the rkwarddev script instead!

function preview(){
	
    var df = getValue("mod_df");
    var syntax = getValue("mod_syntax");
    var func = getValue("mod_func");
    var est = getValue("mod_est");
    var miss = getValue("mod_miss");
    var std_lv = getValue("mod_std_lv");
    
    // Summary options
    var s_fit = getValue("sum_fit");
    var s_std = getValue("sum_std");
    var s_r2 = getValue("sum_r2");
    var s_plot = getValue("sum_plot");
    
    var cmd_fit = "";
    
    if (df != "" && syntax != "") {
        var safe_syntax = syntax.replace(/\"/g, "\\\"");
        cmd_fit = "lavaan::" + func + "(model = \"" + safe_syntax + "\", data = " + df;
        
        if (est != "ML") cmd_fit += ", estimator = \"" + est + "\"";
        if (miss != "listwise") cmd_fit += ", missing = \"" + miss + "\"";
        if (std_lv == "1") cmd_fit += ", std.lv = TRUE";
        
        cmd_fit += ")";
    }
  
    if (cmd_fit != "") {
        echo("sem_fit <- " + cmd_fit + "\n");
        
        // Text preview
        echo("res_output <- capture.output(summary(sem_fit, fit.measures=TRUE, standardized=TRUE))\n");
        echo("rk.print.literal(paste(res_output, collapse=\"\n\"))\n");
        
        // Plot preview (if checked)
        if (s_plot == "1") {
             echo("rk.graph.on()\n");
             echo("semPlot::semPaths(sem_fit, whatLabels=\"std\", layout=\"tree\", residuals=FALSE)\n");
             echo("rk.graph.off()\n");
        }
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

    var df = getValue("mod_df");
    var syntax = getValue("mod_syntax");
    var func = getValue("mod_func");
    var est = getValue("mod_est");
    var miss = getValue("mod_miss");
    var std_lv = getValue("mod_std_lv");
    
    // Summary options
    var s_fit = getValue("sum_fit");
    var s_std = getValue("sum_std");
    var s_r2 = getValue("sum_r2");
    var s_plot = getValue("sum_plot");
    
    var cmd_fit = "";
    
    if (df != "" && syntax != "") {
        var safe_syntax = syntax.replace(/\"/g, "\\\"");
        cmd_fit = "lavaan::" + func + "(model = \"" + safe_syntax + "\", data = " + df;
        
        if (est != "ML") cmd_fit += ", estimator = \"" + est + "\"";
        if (miss != "listwise") cmd_fit += ", missing = \"" + miss + "\"";
        if (std_lv == "1") cmd_fit += ", std.lv = TRUE";
        
        cmd_fit += ")";
    }
  
    if (cmd_fit != "") {
        echo("sem_fit <- " + cmd_fit + "\n");
    }
  
}

function printout(is_preview){
	// read in variables from dialog


	// printout the results
	if(!is_preview) {
		new Header(i18n("Fit SEM Model results")).print();	
	}
    var df = getValue("mod_df");
    var syntax = getValue("mod_syntax");
    var func = getValue("mod_func");
    var est = getValue("mod_est");
    var miss = getValue("mod_miss");
    var std_lv = getValue("mod_std_lv");
    
    // Summary options
    var s_fit = getValue("sum_fit");
    var s_std = getValue("sum_std");
    var s_r2 = getValue("sum_r2");
    var s_plot = getValue("sum_plot");
    
    var cmd_fit = "";
    
    if (df != "" && syntax != "") {
        var safe_syntax = syntax.replace(/\"/g, "\\\"");
        cmd_fit = "lavaan::" + func + "(model = \"" + safe_syntax + "\", data = " + df;
        
        if (est != "ML") cmd_fit += ", estimator = \"" + est + "\"";
        if (miss != "listwise") cmd_fit += ", missing = \"" + miss + "\"";
        if (std_lv == "1") cmd_fit += ", std.lv = TRUE";
        
        cmd_fit += ")";
    }
  
    if (cmd_fit != "") {
        echo("rk.header(\"SEM Analysis (" + func + ")\", level=3);\n");
        echo("rk.header(\"Model Syntax\", level=4);\n");
        echo("rk.print.literal(\"" + safe_syntax + "\")\n");
        
        // Build summary command
        var sum_args = "fit.measures = " + (s_fit=="1" ? "TRUE" : "FALSE");
        sum_args += ", standardized = " + (s_std=="1" ? "TRUE" : "FALSE");
        sum_args += ", rsquare = " + (s_r2=="1" ? "TRUE" : "FALSE");
        
        // Capture text output and print to HTML
        echo("res_output <- capture.output(summary(sem_fit, " + sum_args + "))\n");
        echo("rk.print.literal(paste(res_output, collapse=\"\n\"))\n");
        
        // Plot if requested
        if (s_plot == "1") {
            echo("rk.header(\"Path Diagram\", level=4);\n");
            echo("rk.graph.on()\n");
            echo("semPlot::semPaths(sem_fit, whatLabels=\"std\", layout=\"tree\", residuals=FALSE, edge.label.cex=1.0)\n");
            echo("rk.graph.off()\n");
        }
    }
  
	if(!is_preview) {
		//// save result object
		// read in saveobject variables
		var modSaveObj = getValue("mod_save_obj");
		var modSaveObjActive = getValue("mod_save_obj.active");
		var modSaveObjParent = getValue("mod_save_obj.parent");
		// assign object to chosen environment
		if(modSaveObjActive) {
			echo(".GlobalEnv$" + modSaveObj + " <- sem_fit\n");
		}	
	}

}

