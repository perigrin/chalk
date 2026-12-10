my @args = ('o', 'm', 1, 2); my $dyn = @args > 2 ? ( splice @args, 1, 1 ) : undef; print "$dyn|@args\n";
