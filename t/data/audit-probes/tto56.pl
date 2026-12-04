sub f1 { 1 } my $r = \&f1; print $r == \&f1 ? "same" : "diff", \&f1 == $r ? "same" : "diff", $r == main->can("f1") ? "same" : "diff", "\n";
