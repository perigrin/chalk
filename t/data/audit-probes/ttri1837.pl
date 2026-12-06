use strict; my $u; my $c = eval { $#$u }; print ref($u) || "undef", $c // "u", $@ ? "died" : "ok", "\n";
