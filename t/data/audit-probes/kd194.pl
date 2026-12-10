my @st = ({ v => 1 }); my $cur = $st[0]; push @st, { v => 2 }; $cur->{v} .= 'z'; print "$st[0]{v} $st[1]{v}\n";
