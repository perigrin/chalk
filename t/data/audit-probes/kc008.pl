our $Y = $ENV{CHALK_NO_SUCH} // 'abc'; (my $t = $Y) =~ s/b/B/; (my $u = $Y) =~ tr/a-z/A-Z/; print "$Y $t $u\n";
