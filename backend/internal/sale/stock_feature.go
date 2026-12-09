package sale

import (
	"context"
	"errors"

	"connectrpc.com/connect"
	"github.com/jackc/pgx/v5"

	posv1 "github.com/syahridho/pos/gen/pos/v1"
	"github.com/syahridho/pos/internal/auth"
)

type stockFeatureStore interface {
	GetStockFeatureSetting(ctx context.Context) (bool, error)
	UpdateStockFeatureSetting(ctx context.Context, stockFeatureEnabled bool) (bool, error)
}

func (s *Service) stockFeatureQueries() stockFeatureStore {
	if s.sfq != nil {
		return s.sfq
	}
	return s.q
}

func (s *Service) isStockFeatureEnabled(ctx context.Context, q stockFeatureStore) (bool, error) {
	enabled, err := q.GetStockFeatureSetting(ctx)
	if errors.Is(err, pgx.ErrNoRows) {
		return false, nil
	}
	if err != nil {
		return false, err
	}
	return enabled, nil
}

func shouldDeductStock(storeStockEnabled bool, productTrackStock bool) bool {
	return storeStockEnabled && productTrackStock
}

func (s *Service) GetStockFeatureSetting(
	ctx context.Context,
	_ *connect.Request[posv1.GetStockFeatureSettingRequest],
) (*connect.Response[posv1.GetStockFeatureSettingResponse], error) {
	if _, ok := auth.FromContext(ctx); !ok {
		return nil, connect.NewError(connect.CodeUnauthenticated, errors.New("sesi tidak valid, silakan login kembali"))
	}

	enabled, err := s.isStockFeatureEnabled(ctx, s.stockFeatureQueries())
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.GetStockFeatureSettingResponse{Enabled: enabled}), nil
}

func (s *Service) UpdateStockFeatureSetting(
	ctx context.Context,
	req *connect.Request[posv1.UpdateStockFeatureSettingRequest],
) (*connect.Response[posv1.UpdateStockFeatureSettingResponse], error) {
	if err := auth.RequireOwner(ctx); err != nil {
		return nil, err
	}

	enabled, err := s.stockFeatureQueries().UpdateStockFeatureSetting(ctx, req.Msg.Enabled)
	if err != nil {
		return nil, connect.NewError(connect.CodeInternal, err)
	}
	return connect.NewResponse(&posv1.UpdateStockFeatureSettingResponse{Enabled: enabled}), nil
}
