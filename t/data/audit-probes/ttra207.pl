my %h = (a => 1); sub c { $h{a} = 9; "c" } sub r { return (@h{"a"}, c()) } my $v = (r())[1]; print "$v\n";
