use 5.010;
use strict;
use warnings;
use ExtUtils::MakeMaker;
use ExtUtils::CppGuess;
use Alien::SentencePiece;

my $cflags   = Alien::SentencePiece->cflags // '';
my $libs     = Alien::SentencePiece->libs   // '-lsentencepiece';
my $guess    = ExtUtils::CppGuess->new();
my %cpp_opts = $guess->makemaker_options();
$cpp_opts{CCFLAGS} = ($cpp_opts{CCFLAGS} // '') . ' -std=c++17';

WriteMakefile(
    NAME               => 'PDL::ML::Token::SentencePiece',
    AUTHOR             => q{C.J. Collier <cjac@google.com>},
    VERSION_FROM       => 'lib/PDL/ML/Token/SentencePiece.pm',
    ABSTRACT_FROM      => 'lib/PDL/ML/Token/SentencePiece.pm',
    LICENSE            => 'perl_5',
    MIN_PERL_VERSION   => '5.010',
    CONFIGURE_REQUIRES => {
        'Alien::SentencePiece' => '0.011',
        'ExtUtils::MakeMaker'  => '0',
        'ExtUtils::CppGuess'   => '0.26',
    },
    TEST_REQUIRES => { 'Test::More' => '0.88' },
    PREREQ_PM     => { 'PDL' => '2.080', 'Carp' => '0' },
    %cpp_opts,
    INC           => '-I. ' . $cflags,
    LIBS          => [ $libs ],
    XSOPT         => '-C++',
    clean         => { FILES => 'PDL-ML-Token-SentencePiece-* *.o SentencePiece.bs SentencePiece.c' },
    META_MERGE    => {
        'meta-spec' => { version => 2 },
        resources   => {
            repository => { type => 'git', url => 'https://github.com/PDLPorters/PDL-ML-Token-SentencePiece.git', web => 'https://github.com/PDLPorters/PDL-ML-Token-SentencePiece' },
            bugtracker => { web => 'https://github.com/PDLPorters/PDL-ML-Token-SentencePiece/issues' },
        },
    },
);
