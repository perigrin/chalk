use strict; my $u; my $c = eval { $u->m; 1 }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
