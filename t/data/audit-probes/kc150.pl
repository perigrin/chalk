my $st = {}; for my $k (qw(a b a)) { my $memo = $st->{body}{$k} //= {}; $memo->{n}++ } print "$st->{body}{a}{n} $st->{body}{b}{n}\n";
