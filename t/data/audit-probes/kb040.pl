my $s = $ENV{CHALK_NO_SUCH} // "a,b,,c,,"; my @p = split /,/, $s; my $n = () = split /,/, $s, -1; print scalar(@p), " $n\n";
