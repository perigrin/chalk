sub f { return ('ab', 'cd') } my $n = grep { s/a/A/ } f(); print "[$n]\n";
