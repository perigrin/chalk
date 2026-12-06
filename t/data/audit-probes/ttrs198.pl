sub r { my $x = shift; return "t" if $x; localtime(0) } my @a = r(0); print scalar(@a), "\n";
