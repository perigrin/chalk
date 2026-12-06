our $g = 1; our $h; *h = \$g; print \$g == \$h ? "same" : "diff", "\n";
