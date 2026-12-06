use strict; my $u; my $c = eval { delete $u->{a}; 1 }; print ref($u) || "undef", "\n";
