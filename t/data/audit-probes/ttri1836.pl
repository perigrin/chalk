use strict; my $u; my $c = eval { "@$u" }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
