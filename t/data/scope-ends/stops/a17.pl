use v5.42; no warnings;
package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } sub DESTROY ($s) { print "-$s->{n} " } }
our @keep; package X { sub DESTROY ($s) { print "X$s->{n} "; push @main::keep, $s if $s->{n}++ < 2 } } { my $x = bless {n=>0}, "X"; } print "k", scalar(@keep), " "; @keep = (); print "k", scalar(@keep), " "; @keep = (); print "k", scalar(@keep), " end\n";
