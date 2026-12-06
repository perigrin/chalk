my $s = "a b"; sub r { my $x = shift; return "t" if $x; split " ", $s } my @a = r(0); print scalar(@a), "@a\n";
