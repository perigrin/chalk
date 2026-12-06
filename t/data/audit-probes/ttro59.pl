package TH; sub TIEHASH { bless {}, shift } sub FETCH { "v:$_[1]" } sub EXISTS { 1 } package main; tie my %h, "TH"; print $h{a}, $h{b}, exists $h{zz} ? "e" : "n", "@h{qw(x y)}", "\n";
