package A; sub hi { "A" } package B; sub hi { "B" } package main; my $o = bless {}, 'A'; print $o->hi; bless $o, 'B'; print $o->hi, "\n";
