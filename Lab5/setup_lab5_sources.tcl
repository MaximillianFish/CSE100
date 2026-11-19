# ---------------------------------------------------------------------------
# Lab 5 (CSE 100) - project source setup
#
# Run this ONCE in the Vivado Tcl console while the Lab05 project is open:
#     source /home/maxfish/School/2026-Fall/CSE100-Digital-Design/Lab05/setup_lab5_sources.tcl
#
# It is idempotent: running it twice will not create duplicates.
#
# What it does:
#   1. Removes the Lab 4 external references (../Lab04/... paths) from sources_1.
#   2. Adds every .v file under Lab05.srcs/sources_1/new and .../imports/.
#   3. Adds the Lab 4 FSM testbench to sim_1 as a starting point.
#   4. Sets the top module to 'top' (it is currently auto-set to qsec_clks).
# ---------------------------------------------------------------------------

set projdir [file normalize [file dirname [info script]]]
set srcdir  "$projdir/Lab05.srcs/sources_1"

# --- 1. drop stale references (Lab 4 tree + the duplicate qsec_clks.v in the
#        project root; qsec_clks now lives under sources_1/imports/Lab 4) -----
set stale {}
foreach f [get_files -of_objects [get_filesets sources_1]] {
    if {[string match "*Lab04*" $f] || [file normalize $f] eq [file normalize "$projdir/qsec_clks.v"]} {
        lappend stale $f
    }
}
if {[llength $stale]} {
    puts "Removing stale references:"
    foreach f $stale { puts "  - $f" }
    remove_files $stale
}

# --- 2. add the in-project RTL sources --------------------------------------
set addlist {}
foreach d [list "$srcdir/new" "$srcdir/imports/Lab 3" "$srcdir/imports/Lab 4"] {
    foreach f [lsort [glob -nocomplain -directory $d *.v]] { lappend addlist $f }
}
set added 0
foreach f $addlist {
    if {[llength [get_files -quiet $f]] == 0} {
        add_files -norecurse -fileset sources_1 $f
        incr added
    }
}
puts "Added $added RTL source file(s)."

# --- 3. add the simulation testbench --------------------------------------
foreach f [lsort [glob -nocomplain -directory "$projdir/Lab05.srcs/sim_1/new" *.v]] {
    if {[llength [get_files -quiet $f]] == 0} {
        add_files -norecurse -fileset sim_1 $f
        puts "Added testbench: $f"
    }
}

# --- 4. top module ---------------------------------------------------------
set_property top top [get_filesets sources_1]
set_property top FSM_Test_Bench [get_filesets sim_1]
update_compile_order -fileset sources_1

# --- report ---------------------------------------------------------------
puts "-------------------------------------------------------------"
puts "RTL files in project: [llength [get_files -of_objects [get_filesets sources_1]]]"
foreach f [get_files -of_objects [get_filesets sources_1]] { puts "  [file tail $f]" }
puts "Top module: [get_property top [get_filesets sources_1]]"
puts "-------------------------------------------------------------"
