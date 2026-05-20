import UIKit

final class ColorCell: UICollectionViewCell {
    static let identifier = "ColorCell"
    
    let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    var borderedView: UIView = {
        let view = UIView()
        view.layer.borderWidth = 3
        view.layer.cornerRadius = 8
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupColorView()
        setupBorderedView()
    }
    
    override var isSelected: Bool {
        didSet {
            borderedView.isHidden = isSelected ? false : true
        }
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    private func setupColorView() {
        contentView.addSubview(colorView)
        NSLayoutConstraint.activate([
            colorView.heightAnchor.constraint(equalToConstant: 40),
            colorView.widthAnchor.constraint(equalToConstant: 40),
            colorView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            colorView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    private func setupBorderedView() {
        contentView.addSubview(borderedView)
        borderedView.isHidden = true
        NSLayoutConstraint.activate([
            borderedView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 0),
            borderedView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: 0),
            borderedView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 0),
            borderedView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: 0)
        ])
    }
}
