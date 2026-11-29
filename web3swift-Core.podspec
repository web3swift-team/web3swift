Pod::Spec.new do |spec|
    spec.name = 'web3swift-Core'
    spec.module_name = 'Web3Core'
    spec.version = '3.3.3'
    spec.ios.deployment_target = '13.0'
    spec.osx.deployment_target = '10.15'
    spec.license = { :type => 'Apache License 2.0', :file => 'LICENSE.md' }
    spec.summary = 'Core of web3swift library'
    spec.homepage = 'https://github.com/web3swift-team/web3swift'
    spec.author = { 'Alex Vlasov' => 'alex.m.vlasov@gmail.com', 'Anton Grigorev' => 'antongrigorjev2010@gmail.com', 'Petr Korolev' => 'sky4winder@gmail.com', 'Yaroslav Yashin' => 'yaroslav.yashin@gmail.com' }
    spec.source = { :git => 'https://github.com/web3swift-team/web3swift.git', :tag => spec.version.to_s }
    spec.swift_version = '5.9'
    spec.source_files = 'Sources/Web3Core/**/*.swift'
    spec.dependency 'CSecp256k1', '~> 0.2.0'
    spec.dependency 'BigInt', '~> 5.2.0'
    spec.dependency 'CryptoSwift', '>= 1.5.1', '< 2.0'

    spec.test_spec 'CryptoTests' do |test|
        test.source_files = 'Tests/CocoaPods/*.swift'
    end
end
