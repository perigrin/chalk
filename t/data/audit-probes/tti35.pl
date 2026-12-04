my $s = ""; my %d = (a => sub { "A" }, b => sub { "B$_[0]" }); for my $k (qw(a b c)) { $s .= ($d{$k} // sub { "?" })->($k) } print "$s\n";
