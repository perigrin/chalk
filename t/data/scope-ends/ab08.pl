use v5.42; no warnings;
package X { sub DESTROY ($s) { print "X$s->[0] "; exit 5 if $s->[0] == 1 } } my $y = bless [2], "X"; { my $x = bless [1], "X"; } print "never\n";
