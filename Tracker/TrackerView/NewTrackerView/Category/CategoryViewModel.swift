import Foundation

final class CategoryViewModel {
    var categories: [IsSelectedCategory] = [] {
        didSet {
            onCategoryChanged?(())
        }
    }
    
    private let trackerCategoryStore = TrackerCategoryStore()
    
    var onCategoryChanged: Binding<Void>?
    
    private func setDelegate() {
        trackerCategoryStore.delegate = self
        loadCategories()
    }
    
    private func loadCategories() {
        let trackerCategories = trackerCategoryStore.trackerCategories
        categories = convertCategories(categories: trackerCategories)
    }
    
    func convertCategories(categories: [TrackerCategory]) -> [IsSelectedCategory] {
        let isSelectedCategory = categories.map {
            IsSelectedCategory(name: $0.title, isSelect: false)
        }
        return isSelectedCategory
    }
    
    func renameCategory(index: Int, newName: String) {
        let oldName = categories[index].name
        do {
            try trackerCategoryStore.renameCategory(category: oldName, newTitle: newName)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func createNewCategory(name: String) {
        do {
            try trackerCategoryStore.createNewCategory(name: name)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func deleteCategory(name: String) {
        do {
            try trackerCategoryStore.deleteCategory(category: name)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func updateCellsNames(category: String, onSelectedCategories: inout [IsSelectedCategory]) {
        for index in onSelectedCategories.indices {
            onSelectedCategories[index].isSelect = onSelectedCategories[index].name == category
        }
    }
    
    func numberOfRowsInSection() -> Int {
        categories.count
    }
    
    func currentCellName(indexPath: Int) -> String {
        categories[indexPath].name
    }
    
    func currentCellIsSelect(indexPath: Int) -> Bool {
        !categories[indexPath].isSelect
    }
    
    func storeCurrentCategory(indexPath: Int) {
        NewTrackerStorage.currentCategory = categories[indexPath].name
    }
    
    func prepare() {
        updateCellsNames(category: NewTrackerStorage.currentCategory, onSelectedCategories: &categories)
        setDelegate()
    }
    
    func isEmptyCategory() -> Bool {
        categories.isEmpty
    }
}

extension CategoryViewModel: TrackerCategoryStoreDelegate {
    func didUpdate() {
        self.loadCategories()
    }
}
