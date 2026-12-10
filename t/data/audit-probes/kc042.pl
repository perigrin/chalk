my $r = { a => [1] }; $r->{a}[0] .= 'z'; $r->{b}[1] ||= 'n'; print "$r->{a}[0] ", scalar(@{ $r->{b} }), defined $r->{b}[0] ? 'd' : 'u', "\n";
