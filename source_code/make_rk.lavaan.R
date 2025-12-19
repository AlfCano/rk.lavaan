local({
  # =========================================================================================
  # 1. Package Definition and Metadata
  # =========================================================================================
  require(rkwarddev)
  rkwarddev.required("0.10-3")

  package_about <- rk.XML.about(
    name = "rk.lavaan",
    author = person(
      given = "Alfonso",
      family = "Cano",
      email = "alfonso.cano@correo.buap.mx",
      role = c("aut", "cre")
    ),
    about = list(
      desc = "An RKWard plugin for Structural Equation Modeling (SEM) and Confirmatory Factor Analysis (CFA) using 'lavaan' and 'semPlot'.",
      version = "0.0.1", # FROZEN
      url = "https://github.com/AlfCano/rk.lavaan",
      license = "GPL (>= 3)"
    )
  )

  # Menu Hierarchy
  common_hierarchy <- list("analysis", "Structural Equation Modeling (lavaan)")

  # =========================================================================================
  # 2. JS Helper
  # =========================================================================================
  js_parse_helper <- "
    function parseVar(fullPath) {
        if (!fullPath) return {df: '', col: '', raw_col: ''};

        var df = '';
        var raw_col = '';

        if (fullPath.indexOf('[[') > -1) {
            var parts = fullPath.split('[[');
            df = parts[0];
            var inner = parts[1].replace(']]', '');
            raw_col = inner.replace(/[\"']/g, '');
        } else if (fullPath.indexOf('$') > -1) {
            var parts = fullPath.split('$');
            df = parts[0];
            raw_col = parts[1];
        } else {
            raw_col = fullPath;
        }
        return { df: df, raw_col: raw_col };
    }
  "

  # =========================================================================================
  # COMPONENT 1: Model Fit (CFA / SEM)
  # =========================================================================================

  help_model <- rk.rkh.doc(
    title = rk.rkh.title(text = "Fit SEM/CFA Model"),
    summary = rk.rkh.summary(text = "Fit a Structural Equation Model (SEM) or Confirmatory Factor Analysis (CFA) using the lavaan syntax."),
    usage = rk.rkh.usage(text = "Select the dataframe and write the model syntax (use semicolons to separate lines).")
  )

  mod_selector <- rk.XML.varselector(id.name = "mod_selector")

  # Data Source
  mod_df <- rk.XML.varslot(label = "Dataframe", source = "mod_selector", classes = "data.frame", required = TRUE, id.name = "mod_df")

  # Syntax Area
  mod_syntax <- rk.XML.input(
      label = "Model Syntax (Use ';' to separate formulas)",
      initial = "visual =~ x1 + x2 + x3; textual =~ x4 + x5 + x6; speed =~ x7 + x8 + x9",
      id.name = "mod_syntax",
      size = "large"
  )

  # Options
  mod_func <- rk.XML.radio(label = "Analysis Function", options = list(
      "SEM (Structural Equation Model)" = list(val = "sem"),
      "CFA (Confirmatory Factor Analysis)" = list(val = "cfa", chk = TRUE),
      "Growth (Growth Curve Model)" = list(val = "growth")
  ), id.name = "mod_func")

  mod_est <- rk.XML.dropdown(label = "Estimator", options = list(
      "ML (Maximum Likelihood)" = list(val = "ML", chk = TRUE),
      "GLM (Generalized Least Squares)" = list(val = "GLS"),
      "WLS (Weighted Least Squares)" = list(val = "WLS"),
      "MLM (Robust Errors)" = list(val = "MLM"),
      "MLR (Robust Errors & Test)" = list(val = "MLR")
  ), id.name = "mod_est")

  mod_std <- rk.XML.cbox(label = "Standardize Latent Variables (std.lv = TRUE)", value = "1", id.name = "mod_std_lv")
  mod_miss <- rk.XML.dropdown(label = "Missing Data Handling", options = list(
      "Listwise Deletion" = list(val = "listwise", chk = TRUE),
      "FIML (Full Information ML)" = list(val = "fiml")
  ), id.name = "mod_miss")

  mod_summary <- rk.XML.frame(
      rk.XML.cbox(label = "Show Fit Measures", value = "1", chk = TRUE, id.name = "sum_fit"),
      rk.XML.cbox(label = "Show Standardized Solutions", value = "1", chk = TRUE, id.name = "sum_std"),
      rk.XML.cbox(label = "Show R-Squared", value = "1", id.name = "sum_r2"),
      # NEW: Plot option directly in fit dialog
      rk.XML.cbox(label = "Plot Path Diagram (semPlot)", value = "1", id.name = "sum_plot"),
      label = "Output Options"
  )

  mod_save <- rk.XML.saveobj(label = "Save Fit Object as", chk = TRUE, initial = "sem_fit", id.name = "mod_save_obj")
  mod_preview <- rk.XML.preview(mode = "output")

  dialog_model <- rk.XML.dialog(
    label = "Fit SEM/CFA Model",
    child = rk.XML.row(
        mod_selector,
        rk.XML.col(
            mod_df,
            rk.XML.frame(mod_syntax, label = "Lavaan Syntax"),
            rk.XML.tabbook(tabs = list(
                "Estimation" = rk.XML.col(mod_func, mod_est, mod_miss, mod_std),
                "Output" = rk.XML.col(mod_summary, mod_save, mod_preview)
            ))
        )
    )
  )

  js_body_model <- '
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
        var safe_syntax = syntax.replace(/\\"/g, "\\\\\\\"");
        cmd_fit = "lavaan::" + func + "(model = \\\"" + safe_syntax + "\\\", data = " + df;

        if (est != "ML") cmd_fit += ", estimator = \\\"" + est + "\\\"";
        if (miss != "listwise") cmd_fit += ", missing = \\\"" + miss + "\\\"";
        if (std_lv == "1") cmd_fit += ", std.lv = TRUE";

        cmd_fit += ")";
    }
  '

  js_calc_model <- paste0(js_body_model, '
    if (cmd_fit != "") {
        echo("sem_fit <- " + cmd_fit + "\\n");
    }
  ')

  # FIXED: Use capture.output + rk.print.literal for text results
  # ADDED: Plot logic
  js_print_model <- paste0(js_body_model, '
    if (cmd_fit != "") {
        echo("rk.header(\\"SEM Analysis (" + func + ")\\", level=3);\\n");
        echo("rk.header(\\"Model Syntax\\", level=4);\\n");
        echo("rk.print.literal(\\"" + safe_syntax + "\\")\\n");

        // Build summary command
        var sum_args = "fit.measures = " + (s_fit=="1" ? "TRUE" : "FALSE");
        sum_args += ", standardized = " + (s_std=="1" ? "TRUE" : "FALSE");
        sum_args += ", rsquare = " + (s_r2=="1" ? "TRUE" : "FALSE");

        // Capture text output and print to HTML
        echo("res_output <- capture.output(summary(sem_fit, " + sum_args + "))\\n");
        echo("rk.print.literal(paste(res_output, collapse=\\"\\n\\"))\\n");

        // Plot if requested
        if (s_plot == "1") {
            echo("rk.header(\\"Path Diagram\\", level=4);\\n");
            echo("rk.graph.on()\\n");
            echo("semPlot::semPaths(sem_fit, whatLabels=\\"std\\", layout=\\"tree\\", residuals=FALSE, edge.label.cex=1.0)\\n");
            echo("rk.graph.off()\\n");
        }
    }
  ')

  # Preview needs to show text AND plot if requested
  js_preview_model <- paste0(js_body_model, '
    if (cmd_fit != "") {
        echo("sem_fit <- " + cmd_fit + "\\n");

        // Text preview
        echo("res_output <- capture.output(summary(sem_fit, fit.measures=TRUE, standardized=TRUE))\\n");
        echo("rk.print.literal(paste(res_output, collapse=\\"\\n\\"))\\n");

        // Plot preview (if checked)
        if (s_plot == "1") {
             echo("rk.graph.on()\\n");
             echo("semPlot::semPaths(sem_fit, whatLabels=\\"std\\", layout=\\"tree\\", residuals=FALSE)\\n");
             echo("rk.graph.off()\\n");
        }
    }
  ')

  component_model <- rk.plugin.component(
    "Fit SEM Model",
    xml = list(dialog = dialog_model),
    js = list(require=c("lavaan", "semPlot"), calculate = js_calc_model, preview = js_preview_model, printout = js_print_model),
    hierarchy = common_hierarchy,
    rkh = list(help = help_model)
  )

  # =========================================================================================
  # COMPONENT 2: Path Diagram (Dedicated Visualizer)
  # =========================================================================================

  help_path <- rk.rkh.doc(
    title = rk.rkh.title(text = "SEM Path Diagram"),
    summary = rk.rkh.summary(text = "Visualize a fitted lavaan model using 'semPlot' with advanced options."),
    usage = rk.rkh.usage(text = "Select a fitted lavaan object and configure the graph layout.")
  )

  path_selector <- rk.XML.varselector(id.name = "path_selector")
  path_obj <- rk.XML.varslot(label = "Select Fitted Model (lavaan)", source = "path_selector", classes = "lavaan", required = TRUE, id.name = "path_obj")

  path_what <- rk.XML.dropdown(label = "Edge Labels", options = list(
      "Path Coefficients (est)" = list(val = "est", chk=TRUE),
      "Standardized (std)" = list(val = "std"),
      "Names (name)" = list(val = "name"),
      "None (path)" = list(val = "path")
  ), id.name = "path_what")

  path_layout <- rk.XML.dropdown(label = "Layout Style", options = list(
      "Tree (Hierarchical)" = list(val = "tree", chk=TRUE),
      "Circle" = list(val = "circle"),
      "Spring (Force Directed)" = list(val = "spring"),
      "Tree (Left-Right)" = list(val = "tree2")
  ), id.name = "path_layout")

  path_opts <- rk.XML.col(
      rk.XML.cbox(label = "Show Residuals", value = "1", chk = TRUE, id.name = "path_res"),
      rk.XML.cbox(label = "Show Intercepts", value = "1", id.name = "path_int"),
      rk.XML.cbox(label = "Fade Edges by Strength", value = "1", chk = TRUE, id.name = "path_fade")
  )

  path_preview <- rk.XML.preview(mode = "plot")

  dialog_path <- rk.XML.dialog(
    label = "SEM Path Diagram",
    child = rk.XML.row(
        path_selector,
        rk.XML.col(
            path_obj,
            rk.XML.frame(path_what, path_layout, path_opts, label="Graph Settings"),
            path_preview
        )
    )
  )

  js_body_path <- '
    var obj = getValue("path_obj");
    var what = getValue("path_what");
    var layout = getValue("path_layout");
    var res = (getValue("path_res") == "1") ? "TRUE" : "FALSE";
    var ints = (getValue("path_int") == "1") ? "TRUE" : "FALSE";
    var fade = (getValue("path_fade") == "1") ? "TRUE" : "FALSE";

    var cmd = "";

    if (obj != "") {
        cmd = "semPlot::semPaths(" + obj + ", " +
              "whatLabels = \\\"" + what + "\\\", " +
              "layout = \\\"" + layout + "\\\", " +
              "residuals = " + res + ", " +
              "intercepts = " + ints + ", " +
              "fade = " + fade + ", " +
              "edge.label.cex = 1.0, " +
              "style = \\\"lisrel\\\")";
    }
  '

  js_calc_path <- '// No object to save'

  js_print_path <- paste0(js_body_path, '
    if (cmd != "") {
        echo("rk.header(\\"SEM Path Diagram\\", level=3);\\n");
        echo("rk.graph.on()\\n");
        echo(cmd + "\\n");
        echo("rk.graph.off()\\n");
    }
  ')

  js_preview_path <- paste0(js_body_path, '
    if (cmd != "") {
        echo(cmd + "\\n");
    }
  ')

  component_path <- rk.plugin.component(
    "Visualize Path Diagram",
    xml = list(dialog = dialog_path),
    js = list(require=c("lavaan", "semPlot"), calculate = js_calc_path, preview = js_preview_path, printout = js_print_path),
    hierarchy = common_hierarchy,
    rkh = list(help = help_path)
  )

  # =========================================================================================
  # BUILD SKELETON
  # =========================================================================================

  rk.plugin.skeleton(
    about = package_about,
    path = ".",
    xml = list(dialog = dialog_model),
    js = list(
        require = c("lavaan", "semPlot"),
        calculate = js_calc_model,
        printout = js_print_model,
        preview = js_preview_model
    ),
    rkh = list(help = help_model),
    components = list(
        component_path
    ),
    pluginmap = list(
        name = "Fit SEM Model",
        hierarchy = common_hierarchy
    ),
    create = c("pmap", "xml", "js", "desc", "rkh"),
    load = TRUE,
    overwrite = TRUE,
    show = FALSE
  )

  cat("\nPlugin package 'rk.lavaan' (v0.0.1) generated successfully.\n")
  cat("  1. rk.updatePluginMessages(path=\".\")\n")
  cat("  2. devtools::install(\".\")\n")
})
