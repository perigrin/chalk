our @g; print \@g == \@main::g ? "same" : "diff", \@g == *g{ARRAY} ? "same" : "diff", "\n";
