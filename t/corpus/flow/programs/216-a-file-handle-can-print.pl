# a file handle can print
use v5.44;
use IO::File;
open my $fh, '<', '/dev/null' or die;
my $seen = 'no';
if ($fh->can('print')) {
    #: $fh  GlobRef
    $seen = 'yes';
}
