import UIKit

final class ScheduleCell: UITableViewCell {
    static let identifier: String = "ScheduleCell"
    
    var titleLabel: UILabel!
    var switcher: UISwitch!
    var switchToggled: ((Bool) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupTitleLabel()
        setupSwitch()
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
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    private func setupSwitch() {
        let scheduleSwitch = UISwitch()
        scheduleSwitch.translatesAutoresizingMaskIntoConstraints = false
        scheduleSwitch.addTarget(self, action: #selector(switchValueChange), for: .valueChanged)
        switcher = scheduleSwitch
        contentView.addSubview(switcher)
        NSLayoutConstraint.activate([
            scheduleSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            scheduleSwitch.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    @objc
    private func switchValueChange() {
        switchToggled?(switcher.isOn)
    }
}
