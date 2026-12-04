use v5.38; use feature 'defer'; no warnings; my $s = ""; sub f { defer { $s .= "d" } return "r" } my $r = f(); say "$r$s";
