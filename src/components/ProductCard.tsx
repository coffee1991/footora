import { ShoppingCart } from 'lucide-react';
import { Product } from '../lib/supabase';

interface ProductCardProps {
  product: Product;
  onAddToCart: (product: Product) => void;
}

export default function ProductCard({ product, onAddToCart }: ProductCardProps) {
  return (
    <div className="card h-100 shadow-sm hover-card">
      <img
        src={product.image_url}
        className="card-img-top"
        alt={product.name}
        style={{ height: '250px', objectFit: 'cover' }}
      />
      <div className="card-body d-flex flex-column">
        <h5 className="card-title">{product.name}</h5>
        <p className="card-text text-muted small flex-grow-1">{product.description}</p>
        <div className="d-flex justify-content-between align-items-center mt-2">
          <span className="badge bg-secondary text-uppercase">{product.category}</span>
          <span className="text-muted small">{product.stock} en stock</span>
        </div>
        <div className="d-flex justify-content-between align-items-center mt-3">
          <h4 className="mb-0 text-primary">${product.price.toFixed(2)}</h4>
          <button
            className="btn btn-primary"
            onClick={() => onAddToCart(product)}
          >
            <ShoppingCart size={18} className="me-1" />
            Agregar
          </button>
        </div>
      </div>
    </div>
  );
}
