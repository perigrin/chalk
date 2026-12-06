use strict; my $u; my $c = eval { $u->(); 1 }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
