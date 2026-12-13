import Foundation
import CarPlay
import MediaPlayer

final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
    private var interfaceController: CPInterfaceController?

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController
        let rootTemplate = buildRootTabBar()
        interfaceController.setRootTemplate(rootTemplate, animated: true, completion: nil)
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        self.interfaceController = nil
    }

    private func buildRootTabBar() -> CPTabBarTemplate {
        let platformsList = buildPlatformsTemplate()
        let nowPlaying = CPNowPlayingTemplate.shared

        return CPTabBarTemplate(templates: [platformsList, nowPlaying])
    }

    private func buildPlatformsTemplate() -> CPListTemplate {
        let items: [CPListItem] = MediaPlatform.allCases.map { platform in
            let item = CPListItem(
                text: platform.rawValue,
                detailText: "Luaj audion në sfond nga \(platform.rawValue)"
            )
            item.handler = { [weak self] _, completion in
                self?.openNowPlaying(for: platform)
                completion()
            }
            return item
        }

        let section = CPListSection(items: items, header: "Platformat Media", sectionIndexTitle: nil)
        let template = CPListTemplate(title: "CarStreamPro", sections: [section])
        template.tabImage = UIImage(systemName: "play.tv.fill")
        return template
    }

    private func openNowPlaying(for platform: MediaPlatform) {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: "\(platform.rawValue) Audio Stream",
            MPMediaItemPropertyArtist: "CarStreamPro"
        ]
        interfaceController?.pushTemplate(CPNowPlayingTemplate.shared, animated: true, completion: nil)
    }
}
