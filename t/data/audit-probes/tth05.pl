my $s = "a1-b22_c333"; my @m = $s =~ /([^\d\W_]+)(\d+)/g; my @n = $s =~ /[^a-z0-9]/g; my @o = $s =~ /[\d]+/g; print "@m|@n|@o\n";
