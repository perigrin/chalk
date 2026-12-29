use v5.42; no warnings;
my $r = [3]; my $q = $r; undef @$r; print "k@$q\n"; my $h = {a=>1}; undef %$h; print "z", join(",", %$h), "\n";
