use v5.38; use feature 'defer'; no warnings; my $s = ""; for my $i (1..2) { defer { $s .= "d$i" } $s .= "b$i"; } say $s;
