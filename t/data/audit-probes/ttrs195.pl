my $s = "ab"; sub r { my $x = shift; return "t" if $x; $s =~ /(a)(b)/ } my @a = r(0); print scalar(@a), "@a\n";
