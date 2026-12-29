use v5.42; no warnings;
package X { sub DESTROY ($s) { print "X "; exit 5 } } { my $x = bless {}, "X"; } END { print "E\n" }
