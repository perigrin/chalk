use strict; my $u; my $c = eval { local $u->{a} = 1; 1 }; print ref($u) || "undef", "\n";
