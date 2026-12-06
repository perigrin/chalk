our $g = 1; print \$g == \$main::g ? "same" : "diff", \$g == \${"g"} ? "same" : "diff", "\n";
