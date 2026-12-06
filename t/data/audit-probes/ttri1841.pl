use strict; my $u; my $c = eval { my ($p) = @$u; 1 }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
