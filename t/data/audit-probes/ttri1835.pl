use strict; my $u; my @c = eval { @$u{"a"} }; print ref($u) || "undef", $@ ? "died" : "ok", "\n";
