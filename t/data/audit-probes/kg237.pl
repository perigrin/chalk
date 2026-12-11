sub w { ${$_[0]} .= '!' } my @a = ('ab'); my @b = ('cd'); for my $e (@a, @b) { w(\$e); print "[$e]"; } print "[@a @b]\n";
