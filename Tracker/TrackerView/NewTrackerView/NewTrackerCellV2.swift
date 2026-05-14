import UIKit

final class NewTrackerCellV2: UITableViewCell {
    static let identifier: String = "NewTrackerCellV2"
    
    var titleLabel: UILabel!
    var subLabel: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupTitleLabel()
        setupSubLabel()
        setupIcon()
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupTitleLabel() {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17)
        label.textColor = UIColor(named: "Black")
        label.translatesAutoresizingMaskIntoConstraints = false
        titleLabel = label
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            label.bottomAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -1)
        ])
    }
    
    private func setupSubLabel() {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 17)
        label.textColor = UIColor(named: "Gray")
        label.translatesAutoresizingMaskIntoConstraints = false
        subLabel = label
        contentView.addSubview(subLabel)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            label.topAnchor.constraint(equalTo: contentView.centerYAnchor, constant: 1)
        ])
    }
    
    private func setupIcon() {
        let image = UIImageView()
        image.image = UIImage(named: "ArrowIcon")
        image.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(image)
        NSLayoutConstraint.activate([
            image.heightAnchor.constraint(equalToConstant: 24),
            image.widthAnchor.constraint(equalToConstant: 24),
            image.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            image.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }
}
