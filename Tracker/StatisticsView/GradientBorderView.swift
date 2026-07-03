import UIKit

final class GradientBorderView: UIView {
    
    let contentView: UIView = UIView()
    
    var colors: [UIColor] = [.systemBlue, .systemPurple] {
        didSet { updateGradient() }
    }
    
    var startPoint: CGPoint = CGPoint(x: 0, y: 0.5) {
        didSet { gradientLayer.startPoint = startPoint }
    }
    
    var endPoint: CGPoint = CGPoint(x: 1, y: 0.5) {
        didSet { gradientLayer.endPoint = endPoint }
    }
    
    var cornerRadius: CGFloat = 16 {
        didSet { setNeedsLayout() }
    }
    
    var borderWidth: CGFloat = 3 {
        didSet { setNeedsLayout() }
    }
    
    private let gradientLayer = CAGradientLayer()
    private let shapeLayer = CAShapeLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    private func setup() {
        gradientLayer.startPoint = startPoint
        gradientLayer.endPoint = endPoint
        
        layer.addSublayer(gradientLayer)
        gradientLayer.mask = shapeLayer
        
        updateGradient()
        
        setupContentView()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        gradientLayer.frame = bounds
        
        let inset = borderWidth / 2
        
        let path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: inset, dy: inset),
            cornerRadius: cornerRadius
        )
        
        shapeLayer.path = path.cgPath
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = UIColor.black.cgColor
        shapeLayer.lineWidth = borderWidth
        
        contentView.layer.cornerRadius = cornerRadius - borderWidth
        contentView.clipsToBounds = true
    }
    
    private func updateGradient() {
        gradientLayer.colors = colors.map { $0.cgColor }
    }
    
    private func setupContentView() {
        addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: topAnchor, constant: borderWidth),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: borderWidth),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -borderWidth),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -borderWidth)
        ])
    }
}
