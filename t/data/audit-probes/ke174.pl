sub f { return ('ab', 'cd') } for (f()) { tr/a-z/A-Z/; print "$_ " } print "\n";
