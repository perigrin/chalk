package TH; my $n = 0; sub TIEHASH { bless {}, shift } sub FETCH { ++$n } sub STORE { } package main; tie my %h, "TH"; my $x = $h{a} + $h{a}; $h{a} = 5; $h{a}++; print "$x ", $h{a}, "\n";
