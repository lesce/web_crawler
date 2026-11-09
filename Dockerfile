FROM ruby:4.0.9

WORKDIR /app

COPY Gemfile Gemfile.lock .ruby-version ./

RUN bundle install

COPY . .

ENTRYPOINT ["rake"]
CMD ["run"]