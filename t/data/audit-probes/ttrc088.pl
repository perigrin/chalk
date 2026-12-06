my %x = (k => "a"); sub c { $x{k} = 9; "c" } for my $e ($x{k} =~ s/z/b/r) { c(); print $e // "u", "\n" }
