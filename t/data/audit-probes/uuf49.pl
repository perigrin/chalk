use feature 'defer'; no warnings; my $t = ""; sub f { defer { $t .= "d" } $t .= "b"; return "r" } print f(), $t, "\n";
