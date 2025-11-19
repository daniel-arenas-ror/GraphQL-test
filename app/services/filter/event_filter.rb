module Filter
  class EventFilter
    def initialize(scope = Event.all)
      @scope = scope
    end

    def call(filter= {}, limit: 20, offset: 0)
      scope = @scope

      if filter[:category].present?
        scope = scope.where(category: filter[:category])
      end

      if filter[:city].present?
        scope = scope.where(city: filter[:city])
      end

      if filter[:date_from].present? || filter[:date_to].present?
        date_from = filter[:date_from] || (Date.current - 7.days).end_of_day
        date_to = filter[:date_to] || Date.current.beginning_of_day

        scope = scope.where(date: { '$gte': date_from, '$lte': date_to })
      end

      scope.limit(limit).offset(offset)
    end
  end
end
