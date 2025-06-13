import UIKit
import Groove

final class ViewController: UIViewController {
    private let box = UIView(frame: CGRect(x: 140, y: 280, width: 80, height: 80))

    override func viewDidLoad() {
        super.viewDidLoad()
        box.backgroundColor = .systemPink
        view.addSubview(box)
    }
}
