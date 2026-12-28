# ABOUTME: T2 finds a sub's function by its Sub object's address: each one it has built stays alive while
# ABOUTME: it lowers, or a later BEGIN block at a freed one's address would run the earlier block's code.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;
use Chalk::Target::LLVM;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING: chalk's loader compiled had 140 start-up blocks and 80
# functions: 60 modules' start-up was another's, run again.
my ( @seen, $freed );
{
    no warnings 'redefine';
    my $func = \&Chalk::Target::LLVM::Builder::func;
    *Chalk::Target::LLVM::Builder::func = sub {
        $freed += grep { !defined } @seen;
        push @seen, $_[1];
        builtin::weaken( $seen[-1] );
        goto &$func;
    };
}

my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
print $fh "use v5.42;\n", ( map { "BEGIN { our \$x .= '$_' }\n" } 'a' .. 'h' ), "print our \$x, \"\\n\";\n";
close $fh;
my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
is $r->{verdict}, 'SAME', 'each BEGIN block runs, in order' or diag $r->{why} // explain $r;
cmp_ok scalar(@seen), '>=', 8, 'each block is a function';
is $freed, 0, 'no sub is freed while its function is looked up by its address';

done_testing;
