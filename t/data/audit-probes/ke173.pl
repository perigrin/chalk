sub f { return ('ab', 'cd') } for (f()) { s/./X/; print "$_ " } print "\n";
