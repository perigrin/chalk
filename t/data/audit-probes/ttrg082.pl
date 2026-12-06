package P; sub new { bless {}, shift } package main; my $o = P->new; my $r = $o; bless $r, "Q"; print ref($o), $o == $r ? "same" : "diff", "\n";
