package P; sub m { 1 } package Q; our @ISA = "P"; package main; my $o = bless {}, "Q"; print $o->can("m") == P->can("m") ? "same" : "diff", $o->can("m")->($o), "\n";
