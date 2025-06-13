import UIKit
import Groove

final class ViewController: UIViewController {
    private lazy var box: UIView = {
        let view = UIView(frame: CGRect(x: 140, y: 280, width: 80, height: 80))
        view.backgroundColor = .systemPink
        return view
    }()

    private lazy var trigger: UIButton = {
        let configuration = UIButton.Configuration("tap")
        let button = UIButton(configuration: configuration)
        button.addTarget(self, action: #selector(runAnim), for: .touchUpInside)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(box)
        trigger.center = view.center
        view.addSubview(trigger)
    }

    @objc private func runAnim() {
        box.layer.groove {
            $0.scale(to: 1.5, duration: 1)
                .then()
                .rotate(degrees: -45, duration: 1)
                .then()
                .moveY(by: -60, duration: 1)
        }.onComplete {
            print("done")
        }.start()
    }
}
