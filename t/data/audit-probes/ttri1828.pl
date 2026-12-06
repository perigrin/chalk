use strict; my $u; my $c = eval { scalar(@$u) }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
