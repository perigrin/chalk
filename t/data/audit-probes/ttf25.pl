my $x = "abc"; sub c { $x = "zzz"; "c" } my @l = (length $x, c(), length $x); print "@l\n";
