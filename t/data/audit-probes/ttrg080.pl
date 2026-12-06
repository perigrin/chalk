package P; sub new { bless {}, shift } package main; my $o = P->new; my $p = P->new; print $o == $p ? "same" : "diff", $o == $o ? "same" : "diff", "\n";
