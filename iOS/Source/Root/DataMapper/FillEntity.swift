package ios.root.DataMapper

import Foundation

public final class FillEntity {
    public static let shared = FillEntity()
    
    private var coordinator: BootstrapCoordinator?
    
    private init() { }
    
    public func initialize(with coordinator: BootstrapCoordinator) {
        self.coordinator = coordinator
    }
    
    // MARK: - Customer mappings
    
    public func mapCustomerDtoToEntity(_ dto: CustomerDto) -> Customer {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        let entity = Customer()
        entity.id = dto.id
        entity.name = dto.name
        entity.email = dto.email
        return entity
    }
    
    public func mapCustomerEntityToDto(_ entity: Customer) -> CustomerDto {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        var dto = CustomerDto()
        dto.id = entity.id
        dto.name = entity.name
        dto.email = entity.email
        return dto
    }
    
    // MARK: - Product mappings
    
    public func mapProductDtoToEntity(_ dto: ProductDto) -> Product {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        let entity = Product()
        entity.id = dto.id
        entity.name = dto.name
        entity.price = dto.price
        if let categoryId = dto.categoryId {
            if let category = coordinator?.category(for: categoryId) {
                entity.category = category
            } else {
                let cat = Category()
                cat.id = categoryId
                entity.category = cat
            }
        }
        if let vendorId = dto.vendorId {
            if let vendor = coordinator?.vendor(for: vendorId) {
                entity.vendor = vendor
            } else {
                let vend = Vendor()
                vend.id = vendorId
                entity.vendor = vend
            }
        }
        return entity
    }
    
    public func mapProductEntityToDto(_ entity: Product) -> ProductDto {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        var dto = ProductDto()
        dto.id = entity.id
        dto.name = entity.name
        dto.price = entity.price
        dto.categoryId = entity.category?.id
        dto.vendorId = entity.vendor?.id
        return dto
    }
    
    // MARK: - Order mappings
    
    public func mapOrderDtoToEntity(_ dto: OrderDto) -> Order {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        let entity = Order()
        entity.id = dto.id
        if let customer = coordinator?.customer(for: dto.customerId) {
            entity.customer = customer
        } else if let cid = dto.customerId {
            let c = Customer()
            c.id = cid
            entity.customer = c
        }
        
        var products: [Product] = []
        for pid in dto.productIds {
            if let p = coordinator?.product(for: pid) {
                products.append(p)
            } else {
                let p = Product()
                p.id = pid
                products.append(p)
            }
        }
        entity.products = products
        entity.date = dto.date
        entity.total = dto.total
        return entity
    }
    
    public func mapOrderEntityToDto(_ entity: Order) -> OrderDto {
        guard coordinator != nil else {
            fatalError("FillEntity: initialize(with:) must be called before mapping.")
        }
        var dto = OrderDto()
        dto.id = entity.id
        dto.customerId = entity.customer?.id ?? ""
        dto.productIds = entity.products.map { $0.id }
        dto.date = entity.date
        dto.total = entity.total
        return dto
    }
    
    // MARK: - Master data mappings
    
    public func mapCategoryDtoToEntity(_ dto: CategoryDto) -> Category {
        let category = Category()
        category.id = dto.id
        category.name = dto.name
        return category
    }
    
    public func mapCategoryEntityToDto(_ entity: Category) -> CategoryDto {
        var dto = CategoryDto()
        dto.id = entity.id
        dto.name = entity.name
        return dto
    }
    
    public func mapVendorDtoToEntity(_ dto: VendorDto) -> Vendor {
        let vendor = Vendor()
        vendor.id = dto.id
        vendor.name = dto.name
        return vendor
    }
    
    public func mapVendorEntityToDto(_ entity: Vendor) -> VendorDto {
        var dto = VendorDto()
        dto.id = entity.id
        dto.name = entity.name
        return dto
    }
}