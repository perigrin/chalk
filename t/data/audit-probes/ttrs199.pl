sub r { my $x = shift; return "t" if $x; unpack("A1 A1", "ab") } my @a = r(0); print scalar(@a), "@a\n";
