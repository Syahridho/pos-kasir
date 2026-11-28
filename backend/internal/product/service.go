package product

import (
	"context"
	"errors"
	"strings"

	"connectrpc.com/connect"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/db"
)

type Service struct {
	q *db.Queries
}

func NewService(q *db.Queries) *Service {
	return &Service{q: q}
}

func (s *Service) CreateProduct(
	ctx context.Context,
	req *connect.Request[posv1.CreateProductRequest],
) (*connect.Response[posv1.CreateProductResponse], error) {

	name := strings.TrimSpace(req.Msg.Name)
	if name == "" {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("nama wajib diisi"))
	}
	if req.Msg.Price < 0 {
		return nil, connect.NewError(connect.CodeInvalidArgument, errors.New("harga tidak boleh negatif"))
	}

	p, err := s.q.CreateProduct(ctx, db.CreateProductParams{
		Name:     name,
		Price:    req.Msg.Price,
		ImageUrl: strings.TrimSpace(req.Msg.ImageUrl),
	})
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	return connect.NewResponse(&posv1.CreateProductResponse{
		Product: toProto(p),
	}), nil
}

func (s *Service) ListProducts(
	ctx context.Context,
	req *connect.Request[posv1.ListProductsRequest],
) (*connect.Response[posv1.ListProductsResponse], error) {

	rows, err := s.q.ListProducts(ctx)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}

	out := make([]*posv1.Product, 0, len(rows))
	for _, p := range rows {
		out = append(out, toProto(p))
	}

	return connect.NewResponse(&posv1.ListProductsResponse{Products: out}), nil
}

func toProto(p db.Product) *posv1.Product {
	return &posv1.Product{
		Id:       p.ID.String(),
		Name:     p.Name,
		Price:    p.Price,
		IsActive: p.IsActive,
		ImageUrl: p.ImageUrl,
	}
}