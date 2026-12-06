use strict; my $u; my $c = eval { my @s = reverse @$u; 1 }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
