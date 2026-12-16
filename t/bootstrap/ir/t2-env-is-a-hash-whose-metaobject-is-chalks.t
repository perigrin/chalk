# ABOUTME: %ENV is a hash whose metaobject is chalk's (Chalk::Impl::ENV): a read of $ENV{KEY} is its
# ABOUTME: FETCH (getenv through Chalk::Native), as perl 5.44; what else of %ENV stays refused by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();
use Chalk::Target::LLVM ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

local $ENV{CHALK_ENV_T} = 'set here';
for my $src (
    q{print $ENV{CHALK_ENV_T}, "\n";},
    q{print $ENV{CHALK_NO_SUCH} // 'u', "\n";},
    q{sub home { return $ENV{CHALK_ENV_T} } print length home(), "\n";},
) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

# THE READ IS THE METAOBJECT'S: the lowered program calls Chalk::Impl::ENV's
# FETCH, not getenv inline (inlining is a later pass's, plan decision 5).
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh qq{print \$ENV{CHALK_ENV_T}, "\\n";\n}; close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ( $graphs, $mop ) { my $g = $graphs->{'main::__PROGRAM__'} or return (); return ( [ 'main::__PROGRAM__', $g->returns->[0] ] ) };
    my ($units) = Chalk::CodeGen::Pipeline->new->run_detail( $json, $select, program_mode => 1 );
    my $ll = ( $units // [] )->[0]{ll} // '';
    like $ll, qr/Chalk::Impl::ENV/, 'the read goes through Chalk::Impl::ENV';
    unlike $ll, qr/\@t2_env\(i8\* getelementptr/, 'and not getenv inline (of the key a constant)';
    # (FETCH calls libc's getenv through the C functor's CStr: no runtime wrapper)
    like $ll, qr/call i8\* \@getenv\(i8\* /, 'FETCH calls libc getenv itself';
    unlike $ll, qr/\@t2_env(?:_fetch)?\(/, 'through no runtime wrapper (t2_env, t2_env_fetch)';
}

# WHAT ELSE OF %ENV is refused by name where it is compiled (a store, an
# exists, its keys): B::SoN's read of $ENV{KEY} has no memory to order it by.
for my $src ( q{$ENV{CHALK_X} = 'v'; print $ENV{CHALK_X}, "\n";}, q{print exists $ENV{HOME} ? 1 : 0, "\n";} ) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'REFUSED', "refused: $src";
}

done_testing;
