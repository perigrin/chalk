use v5.38; use feature 'defer'; no warnings; my $n = 0; { defer { $n++ } $n += 10; } say $n;
