my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { (@h{"a"}, c()) } my $n = () = r(); my @l = r(); print "$n @l\n";
