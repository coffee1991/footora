import { X, Trash2, Plus, Minus } from 'lucide-react';
import { CartItem } from '../lib/supabase';

interface ShoppingCartProps {
  cartItems: CartItem[];
  onClose: () => void;
  onUpdateQuantity: (index: number, newQuantity: number) => void;
  onRemoveItem: (index: number) => void;
  onCheckout: () => void;
}

export default function ShoppingCart({
  cartItems,
  onClose,
  onUpdateQuantity,
  onRemoveItem,
  onCheckout
}: ShoppingCartProps) {
  const total = cartItems.reduce((sum, item) => sum + item.product.price * item.quantity, 0);

  return (
    <div className="offcanvas offcanvas-end show" style={{ visibility: 'visible' }}>
      <div className="offcanvas-header">
        <h5 className="offcanvas-title">Carrito de Compras</h5>
        <button type="button" className="btn-close" onClick={onClose}></button>
      </div>
      <div className="offcanvas-body d-flex flex-column">
        {cartItems.length === 0 ? (
          <div className="text-center py-5">
            <p className="text-muted">Tu carrito está vacío</p>
          </div>
        ) : (
          <>
            <div className="flex-grow-1" style={{ overflowY: 'auto' }}>
              {cartItems.map((item, index) => (
                <div key={index} className="card mb-3">
                  <div className="card-body">
                    <div className="d-flex">
                      <img
                        src={item.product.image_url}
                        alt={item.product.name}
                        style={{ width: '80px', height: '80px', objectFit: 'cover' }}
                        className="rounded me-3"
                      />
                      <div className="flex-grow-1">
                        <h6 className="mb-1">{item.product.name}</h6>
                        <p className="text-muted small mb-1">Talla: {item.selectedSize}</p>
                        <p className="text-primary fw-bold mb-2">${item.product.price.toFixed(2)}</p>
                        <div className="d-flex align-items-center gap-2">
                          <button
                            className="btn btn-sm btn-outline-secondary"
                            onClick={() => onUpdateQuantity(index, item.quantity - 1)}
                            disabled={item.quantity <= 1}
                          >
                            <Minus size={14} />
                          </button>
                          <span className="fw-bold">{item.quantity}</span>
                          <button
                            className="btn btn-sm btn-outline-secondary"
                            onClick={() => onUpdateQuantity(index, item.quantity + 1)}
                            disabled={item.quantity >= item.product.stock}
                          >
                            <Plus size={14} />
                          </button>
                          <button
                            className="btn btn-sm btn-outline-danger ms-auto"
                            onClick={() => onRemoveItem(index)}
                          >
                            <Trash2 size={14} />
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              ))}
            </div>
            <div className="border-top pt-3 mt-3">
              <div className="d-flex justify-content-between mb-3">
                <h5>Total:</h5>
                <h5 className="text-primary">${total.toFixed(2)}</h5>
              </div>
              <button
                className="btn btn-primary w-100"
                onClick={onCheckout}
              >
                Proceder al Checkout
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
