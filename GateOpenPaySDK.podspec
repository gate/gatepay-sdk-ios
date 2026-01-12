Pod::Spec.new do |s|
  s.name         = "GateOpenPaySDK"
  s.version      = "3.0.1"
  s.summary      = "GateOpenPaySDK XCFramework"
  s.homepage     = "https://github.com/gate/gatepay-sdk-ios"
  s.license      = { :type => "MIT" }
  s.author       = { "Gate" => "gatepay@gate.com" }
  
  s.platform     = :ios
  s.ios.deployment_target = "13.0"
  
  s.source       = { 
    :http => "https://github.com/gate/gatepay-sdk-ios/releases/download/3.0.1/GateOpenPaySDK-3.0.1.xcframework.zip",
    :sha256 => "a591028440c786eaee70506372d38b95488c9173584d75da47c0f4f6307f11b2"
  }
  
  s.vendored_frameworks = "GateOpenPaySDK.xcframework"
end
