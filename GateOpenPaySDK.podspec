Pod::Spec.new do |s|
  s.name         = "GateOpenPaySDK"
  s.version      = "3.0.0"
  s.summary      = "GateOpenPaySDK XCFramework"
  s.homepage     = "https://github.com/gate/gatepay-sdk-ios"
  s.license      = { :type => "MIT" }
  s.author       = { "Gate" => "gatepay@gate.com" }
  
  s.platform     = :ios
  s.ios.deployment_target = "13.0"
  
  s.source       = { 
    :http => "https://github.com/gate/gatepay-sdk-ios/releases/download/3.0.0/GateOpenPaySDK-3.0.0.xcframework.zip",
    :sha256 => "4dd73e14cff962f6e150b95da607891a186d762ae236be80d00195a43ee237f9"
  }
  
  s.vendored_frameworks = "GateOpenPaySDK.xcframework"
end
