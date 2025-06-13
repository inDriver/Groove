import UIKit
import Groove

final class ViewController: UIViewController {
    private lazy var box: UIView = {
        let view = UIView(frame: CGRect(x: 140, y: 280, width: 80, height: 80))
        view.backgroundColor = .systemPink
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(box)
        animate()
    }

    private func animate() {
        box.layer.groove {
            $0.scale(to: 1.5, duration: 1.2)
                .rotate(degrees: -45, duration: 1.2)
                .moveY(by: -60, duration: 1.2)
        }.start()
    }
}
