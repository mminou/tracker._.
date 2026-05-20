import UIKit

final class EmojiCell: UICollectionViewCell {
    static let identifier = "EmojiCell"
    
    var emojiLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 32)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var emojiView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupEmojiView()
    }
    
    override var isSelected: Bool {
        didSet {
            emojiView.isHidden = !isSelected
        }
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    private func setupEmojiLabel() {
        contentView.addSubview(emojiLabel)
        NSLayoutConstraint.activate([
            emojiLabel.heightAnchor.constraint(equalToConstant: 52),
            emojiLabel.widthAnchor.constraint(equalToConstant: 52)
        ])
    }
    
    private func setupEmojiView() {
        contentView.addSubview(emojiView)
        emojiView.backgroundColor = UIColor.lightGray.withAlphaComponent(0.3)
        emojiView.isHidden = true
        setupEmojiLabel()
        NSLayoutConstraint.activate([
            emojiView.topAnchor.constraint(equalTo: contentView.topAnchor),
            emojiView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            emojiView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            emojiView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
    }
}
