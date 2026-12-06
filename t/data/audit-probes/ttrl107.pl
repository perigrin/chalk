sub w { wantarray ? "l" : "s" } print "i:@{[ w() ]} ${\ w() }\n";
