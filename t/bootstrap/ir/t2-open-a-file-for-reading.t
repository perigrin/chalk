# ABOUTME: T2 opens a file by path for reading ("<"): its lines read into an array or in a while
# ABOUTME: loop, and an open that fails is false with $! set. (The `local $/` slurp waits on $/.)
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

# ($$ in each name: perl runs the program first, then chalk's build of it)
my $dir = Chalk::Test::Temp->dir;
my $W = q{open my $w, '+>', "D/F$$" or die; print $w "a\nb\nc\n"; close $w;};
for my $src (
    qq{$W open my \$r, '<', "D/F\$\$" or die "no: \$!"; my \@l = <\$r>; close \$r; print scalar(\@l), " \$l[1]";},
    qq{$W open my \$r, '<', "D/F\$\$" or die; while ( my \$l = <\$r> ) { print "> \$l" } close \$r;},
    q{open my $r, '<', "/nonexistent/x" or print "no: $!\n";},
    # (read through the descriptor as it is asked for, not whole at the open:
    # a device with no size, and a file written again after the open, are read)
    q{open my $r, '<', '/dev/urandom' or die; my $l = <$r>; print defined $l ? "a line\n" : "none\n";},
    qq{$W open my \$r, '<', "D/F\$\$" or die; my \$a = <\$r>; open my \$w2, '+>', "D/F\$\$" or die; print \$w2 "x\\ny\\nz\\nw\\n"; close \$w2; my \@rest = <\$r>; print \$a, \@rest;},
    qq{$W open my \$r, '<', "D/F\$\$" or die; my \$a = <\$r>; my \$b = <\$r>; print eof(\$r) ? "end\\n" : "more\\n"; my \$c = <\$r>; print eof(\$r) ? "end\\n" : "more\\n";},
    qq{$W open my \$r, '<', "D/F\$\$" or die; my \$a = <\$r>; close \$r; my \$b = <\$r>; print \$a, defined \$b ? "more\\n" : "closed\\n";},
) {
    ( my $s = $src ) =~ s/\bD\//$dir\//g;
    my $r = tap("$s\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
