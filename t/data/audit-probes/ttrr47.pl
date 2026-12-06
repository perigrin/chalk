my $tpl = "Hi {name}, you are {age}. {unknown}"; my %v = (name => "Al", age => 30); (my $o = $tpl) =~ s/\{(\w+)\}/exists $v{$1} ? $v{$1} : "?"/ge; print "$o\n";
