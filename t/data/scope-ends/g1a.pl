use v5.42; no warnings;
package G { sub n ($s) { $s->[0] } }
sub f ($o) { local $_ = 1; print $o->n, $o->n } eval { f(bless [1], "G"); 1 } or print "died $@";
print "\n";
