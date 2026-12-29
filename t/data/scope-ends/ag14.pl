use v5.42; no warnings;
package Y { sub DESTROY { my $s = shift; print "Y "; bless $s, "W" } } package W { sub DESTROY { print "W " } } { my $y = bless {}, "Y"; } print "end\n";
