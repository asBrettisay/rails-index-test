class TinLookupsController < ApplicationController
  # Production dataset size for estimation
  PROD_ROW_COUNT = 11_000_000

  def index
    @query = params[:query]
    @tin_lookups_count = TinLookup.count
    @index_type = params[:index_type] || "gin"
    @execution_time = nil

    if @query.present?
      start_time = Time.current

      # Perform search based on selected index type
      # Limit to 50 results to match middesk production usage
      results = case @index_type
      when "gin"
        TinLookup.search_with_gin(@query).limit(50)
      when "gist"
        TinLookup.search_with_gist(@query).limit(50)
      when "trigram"
        TinLookup.search_with_trigram(@query).limit(50)
      when "basic"
        TinLookup.search_basic(@query).limit(50)
      else
        TinLookup.search_with_gin(@query).limit(50)
      end

      # Load all 50 results to measure actual query performance
      all_results = results.to_a

      @execution_time = ((Time.current - start_time) * 1000).round(2)
      @estimated_prod_time = estimate_production_time(@execution_time, @index_type, @tin_lookups_count)

      # Paginate the loaded results for display
      @pagy, @tin_lookups = pagy_array(all_results, limit: 10)
    else
      @tin_lookups = []
    end

    @tin_lookup = TinLookup.new
  end

  def create
    @tin_lookup = TinLookup.new(tin_lookup_params)

    if @tin_lookup.save
      redirect_to tin_lookups_path, notice: "Business was successfully created."
    else
      redirect_to tin_lookups_path, alert: "Error: #{@tin_lookup.errors.full_messages.join(', ')}"
    end
  end

  private

  def tin_lookup_params
    params.require(:tin_lookup).permit(:business_name)
  end

  def estimate_production_time(test_time_ms, index_type, test_row_count)
    # Calculate scaling factor based on index type
    scale_factor = case index_type
    when "gin", "gist"
      # GIN/GiST scale logarithmically due to tree structure
      Math.log(PROD_ROW_COUNT) / Math.log(test_row_count)
    when "trigram"
      # Trigram scales sub-linearly (empirical exponent of 0.7)
      (PROD_ROW_COUNT.to_f / test_row_count) ** 0.7
    when "basic"
      # Sequential scan scales linearly
      PROD_ROW_COUNT.to_f / test_row_count
    else
      1.0
    end

    (test_time_ms * scale_factor).round(2)
  end
end
