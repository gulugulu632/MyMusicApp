platform :ios, '12.0'
use_frameworks! :linkage => :static

target 'myMusicApp' do
  pod 'AFNetworking', '~> 4.0'
  pod 'YYModel', '~> 1.0'
  pod 'Masonry', '~> 1.1'
  pod 'SDWebImage', '~> 5.0'
  pod 'WCDB.objc'
  pod 'LookinServer', :configurations => ['Debug']
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    end
  end
end