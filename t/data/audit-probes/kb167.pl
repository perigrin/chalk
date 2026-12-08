my $s = $ENV{CHALK_NO_SUCH} // 'abc'; my $c = ($s =~ tr/a//); my %h; ($h{t} = $s) =~ tr/a-z/A-Z/; print "$s $h{t}\n";
